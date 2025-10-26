// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ResourceNFT1155} from "./ResourceNFT1155.sol";
import {ItemNFT721} from "./ItemNFT721.sol";

/**
 * @title CraftingSearch (Template)
 * @notice Minimal wiring only. No randomness, no recipes. You will implement logic.
 *
 * TODO:
 * - Implement `search()` with a 60s cooldown that mints 3 random resources via ResourceNFT1155.
 * - Define recipe storage and implement `craft()`:
 *   * burn resources in ResourceNFT1155
 *   * mint item in ItemNFT721
 */
contract CraftingSearch is AccessControl {
    ResourceNFT1155 public resources;
    ItemNFT721 public items;

    // Optional constant for your cooldown if you need it later
    uint256 public constant SEARCH_COOLDOWN = 60;
    uint256 public constant NUM_RESOURCE_TYPES = 3;
    mapping(address => uint256) public lastSearchTimestamp;

    struct Recipe {
        uint256[] resourceIds;
        uint256[] amounts;
    }

    mapping(uint256 => Recipe) internal recipes;

    constructor(address admin, ResourceNFT1155 _resources, ItemNFT721 _items) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        resources = _resources;
        items = _items;
    }

    /// @notice TODO: implement resource search (cooldown + mintBatch on ResourceNFT1155).
    function search() external {
        uint256 lastSearch = lastSearchTimestamp[msg.sender];
        if (lastSearch != 0 ) {
            require(block.timestamp >= lastSearch + SEARCH_COOLDOWN, "CraftingSearch: Cooldown not met");
        }
        lastSearchTimestamp[msg.sender] = block.timestamp;

        uint256[] memory ids = new uint256[](3);
        uint256[] memory amounts = new uint256[](3);

        for (uint256 i = 0; i < 3; i++) {
            ids[i] = _pseudoRandom(i, NUM_RESOURCE_TYPES);
            amounts[i] = 1;
        }

        resources.mintBatch(msg.sender, ids, amounts);
    }

    /// @notice TODO: implement crafting according to recipes (burnBatch + mintTo).
    function craft(uint256 tokenId) external {
        Recipe storage recipe = recipes[tokenId];

        require(recipe.resourceIds.length > 0, "CraftingSearch: Recipe does not exist");

        for (uint256 i = 0; i < recipe.resourceIds.length; i++) {
            uint256 balance = resources.balanceOf(msg.sender, recipe.resourceIds[i]);
            require(balance >= recipe.amounts[i], "CraftingSearch: Insufficient resources");
        }

        resources.burnBatch(msg.sender, recipe.resourceIds, recipe.amounts);

        items.mintTo(msg.sender);
    }

    function _pseudoRandom(uint256 seed, uint256 max) internal view returns (uint256) {
        return uint256(keccak256(abi.encodePacked(block.timestamp, msg.sender, seed))) % max + 1;
    }

    function addRecipe(
        uint256 tokenId,
        uint256[] memory _resourceIds,
        uint256[] memory _amounts
    ) external onlyRole(DEFAULT_ADMIN_ROLE) {
        require(_resourceIds.length == _amounts.length, "CraftingSearch: Mismatched arrays");
        require(tokenId > 0, "CraftingSearch: Token ID cannot be 0"); // Предмети зазвичай починаються з 1

        Recipe storage recipe = recipes[tokenId];
        recipe.resourceIds = _resourceIds;
        recipe.amounts = _amounts;
    }
}
