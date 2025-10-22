// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ResourceNFT1155} from "./ResourceNFT1155.sol";
import {ItemNFT721} from "./ItemNFT721.sol";

/**
 * @dev Responsibilities:
 * - Allow players to "search" for resources (ERC1155) with a 60s cooldown.
 * - Allow players to "craft" items by burning required resources and minting an ERC721 item.
 * - Recipes are stored on-chain and settable by an admin role.
 *
 * The contract uses role-gated calls to `ResourceNFT1155` and `ItemNFT721` which
 * are expected to grant MINTER/BURNER roles to this contract in deployment.
 */
contract CraftingSearch is AccessControl {
    ResourceNFT1155 public resources;
    ItemNFT721 public items;

    // Optional constant for your cooldown if you need it later
    uint256 public constant SEARCH_COOLDOWN = 60;

    mapping(address => uint256) public lastSearch;

    struct Recipe {
        uint256[] ids;
        uint256[] amounts;
    }

    // recipes mapping is internal because Solidity does not allow public
    // getters for mappings to struct types that contain dynamic arrays.
    mapping(uint256 => Recipe) internal recipes;

    /**
     * @notice Return recipe arrays for `itemType`.
     * @param itemType The recipe identifier.
     * @return ids Array of resource ids required by the recipe.
     * @return amounts Corresponding amounts for each resource id.
     */
    function getRecipe(uint256 itemType) external view returns (uint256[] memory ids, uint256[] memory amounts) {
        Recipe storage r = recipes[itemType];
        return (r.ids, r.amounts);
    }

    constructor(address admin, ResourceNFT1155 _resources, ItemNFT721 _items) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        resources = _resources;
        items = _items;
    }

    /**
     * @notice Perform a search to receive 3 random resources.
     * @dev Enforces a per-address cooldown defined by `SEARCH_COOLDOWN`.
     *      Mints three resource tokens (ERC1155) to the caller using
     *      `ResourceNFT1155.mintBatch`. The randomness is pseudo-random and
     *      not suitable for high-value production use.
     */
    function search() external {
        // Allow first search (lastSearch == 0) immediately. Afterwards enforce cooldown.
        require(
            lastSearch[msg.sender] == 0 || block.timestamp >= lastSearch[msg.sender] + SEARCH_COOLDOWN,
            "CraftingSearch: cooldown"
        );
        lastSearch[msg.sender] = block.timestamp;

    // Use prevrandao for randomness where available (replaces difficulty)
    uint256 seed = uint256(keccak256(abi.encodePacked(msg.sender, block.timestamp, block.prevrandao)));

        uint256[] memory ids = new uint256[](3);
        uint256[] memory amounts = new uint256[](3);
        for (uint256 i = 0; i < 3; i++) {
            ids[i] = (seed % 6) + 1;
            amounts[i] = 1;
            seed = uint256(keccak256(abi.encodePacked(seed, i)));
        }

        resources.mintBatch(msg.sender, ids, amounts);
    }

    /**
     * @notice Craft an item of type `itemType` by consuming the required resources.
     * @param itemType The identifier for the recipe / resulting item type.
     * @dev Burns the listed ERC1155 resources from the caller via
     *      `ResourceNFT1155.burnBatch` and mints a new ERC721 item to the caller
     *      via `ItemNFT721.mintTo`. Recipes must be configured by an admin.
     */
    function craft(uint256 itemType) external {
        Recipe storage r = recipes[itemType];
        require(r.ids.length > 0, "CraftingSearch: unknown recipe");

        resources.burnBatch(msg.sender, r.ids, r.amounts);

        items.mintTo(msg.sender);
    }

    /**
     * @notice Set or update the recipe used to craft `itemType`.
     * @param itemType The recipe identifier.
     * @param ids Array of resource ids required by the recipe (ERC1155 ids).
     * @param amounts Corresponding amounts for each resource id.
     * @dev Callable only by DEFAULT_ADMIN_ROLE.
     */
    function setRecipe(uint256 itemType, uint256[] calldata ids, uint256[] calldata amounts) external onlyRole(DEFAULT_ADMIN_ROLE) {
        require(ids.length == amounts.length && ids.length > 0, "CraftingSearch: invalid recipe");
        recipes[itemType] = Recipe({ids: ids, amounts: amounts});
    }
}
