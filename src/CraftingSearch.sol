// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ResourceNFT1155} from "./ResourceNFT1155.sol";
import {ItemNFT721} from "./ItemNFT721.sol";

/**
 * @title CraftingSearch
 * @notice Manages resource gathering and item crafting mechanics for the Cossack Business game.
 * @dev 
 * - Players can search for random resources once every 60 seconds.
 * - Resources are ERC1155 tokens (ResourceNFT1155).
 * - Crafted items are ERC721 tokens (ItemNFT721).
 * - Recipes are defined as mappings between ItemType enums and resource requirements.
 */
contract CraftingSearch is AccessControl {

    /// @notice Reference to the ERC1155 resource contract.
    ResourceNFT1155 public resources;

    /// @notice Reference to the ERC721 item contract.
    ItemNFT721 public items;

    /// @notice The cooldown period (in seconds) between player searches.
    uint256 public constant SEARCH_COOLDOWN = 60;

    /// @notice Number of resources generated per successful search.
    uint256 public constant RESOURCES_PER_SEARCH = 3;

    /// @notice Records the last timestamp when a player performed a search.
    mapping(address => uint256) public lastSearchAt;

    /// @dev Internal nonce used for pseudo-randomness.
    uint256 private nonce;

    /// @notice Enum representing possible craftable item types.
    enum ItemType {
        SABRE,     
        STAFF,     
        ARMOR,     
        BRACELET   
    }

     // --- Resource IDs (consistent with ResourceNFT1155) ---
    uint256 private constant WOOD = 1;
    uint256 private constant IRON = 2;
    uint256 private constant GOLD = 3;
    uint256 private constant LEATHER = 4;
    uint256 private constant STONE = 5;
    uint256 private constant DIAMOND = 6;

    /// @notice Maps an item type to its required resource IDs.
    mapping(ItemType => uint256[]) public recipeIds;

    /// @notice Maps an item type to its required resource amounts.
    mapping(ItemType => uint256[]) public recipeAmounts;

    /// @notice Emitted when a player successfully performs a search.
    /// @param player The address of the player who searched.
    /// @param resourceIds The IDs of resources found.
    /// @param amounts The amounts of each resource.
    event Searched(address indexed player, uint256[] resourceIds, uint256[] amounts);

    /// @notice Emitted when a player successfully crafts an item.
    /// @param player The address of the crafter.
    /// @param itemType The numeric ID of the crafted item type.
    /// @param tokenId The newly minted ERC721 item token ID.
    event Crafted(address indexed player, uint256 itemType, uint256 tokenId);

    /**
     * @notice Contract constructor.
     * @param admin The address assigned the DEFAULT_ADMIN_ROLE.
     * @param _resources The deployed ResourceNFT1155 contract address.
     * @param _items The deployed ItemNFT721 contract address.
     */
    constructor(address admin, ResourceNFT1155 _resources, ItemNFT721 _items) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        resources = _resources;
        items = _items;

        recipeIds[ItemType.SABRE] = [IRON, WOOD, LEATHER];
        recipeAmounts[ItemType.SABRE] = [3, 1, 1];

        recipeIds[ItemType.STAFF] = [WOOD, GOLD, DIAMOND];
        recipeAmounts[ItemType.STAFF] = [2, 1, 1];

        recipeIds[ItemType.ARMOR] = [LEATHER, IRON, GOLD];
        recipeAmounts[ItemType.ARMOR] = [4, 2, 1];

        recipeIds[ItemType.BRACELET] = [IRON, GOLD, DIAMOND];
        recipeAmounts[ItemType.BRACELET] = [4, 2, 2];
    }

    /**
     * @notice Allows a player to search for resources.
     * @dev Can be called only once per 60 seconds per player.
     * Emits a {Searched} event upon success.
     */
    function search() external {
        require(
            block.timestamp >= lastSearchAt[msg.sender] + SEARCH_COOLDOWN,
            "Cooldown has not expired"
        );

        lastSearchAt[msg.sender] = block.timestamp;

        uint256[] memory ids = new uint256[](RESOURCES_PER_SEARCH);
        uint256[] memory amounts = new uint256[](RESOURCES_PER_SEARCH);

        for (uint256 i = 0; i < RESOURCES_PER_SEARCH; i++) {
            ids[i] = _randResource(msg.sender, i);
            amounts[i] = 1;
        }

        resources.mintBatch(msg.sender, ids, amounts);
        emit Searched(msg.sender, ids, amounts);
    }

    /**
     * @notice Crafts an ERC721 item from collected ERC1155 resources.
     * @param itemType The numeric value representing the desired ItemType.
     * @return tokenId The newly created ERC721 token ID.
     * @dev Burns required ERC1155 resources and mints a new ERC721 item.
     * Emits a {Crafted} event upon success.
     */
    function craft(uint256 itemType) external returns (uint256 tokenId) {
        require(
            itemType <= uint256(ItemType.BRACELET), 
            "Invalid item type"
        );

        ItemType item = ItemType(itemType);
        uint256[] memory ids = recipeIds[item];
        uint256[] memory requiredAmounts = recipeAmounts[item];

        require(ids.length > 0, "No recipe");

        for (uint256 i = 0; i < ids.length; i++) {
            require(
                resources.balanceOf(msg.sender, ids[i]) >= requiredAmounts[i],
                "Not enough resources"
            );
        }

        resources.burnBatch(msg.sender, ids, requiredAmounts);
        tokenId = items.mintTo(msg.sender);
        emit Crafted(msg.sender, itemType, tokenId);
    }

    /**
     * @notice Generates a pseudo-random resource ID between 1 and 6.
     * @param player The address of the player initiating the search.
     * @param salt A unique salt value to improve randomness.
     * @return resourceId The randomly selected resource ID.
     */
    function _randResource(address player, uint256 salt) internal returns (uint256) {
        uint256 r = uint256(
            keccak256(abi.encodePacked(block.timestamp, block.prevrandao, player, nonce++, salt))
        );
        return (r % 6) + 1;
    }

}
