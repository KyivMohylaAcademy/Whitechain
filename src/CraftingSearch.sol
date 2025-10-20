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
    /// @notice Reference to the ResourceNFT1155 contract for minting and burning resources
    ResourceNFT1155 public resources;
    /// @notice Reference to the ItemNFT721 contract for minting crafted items
    ItemNFT721 public items;
    /// @notice Nonce for pseudo-random number generation
    uint randNonce = 0;
    /// @notice Cooldown period between searches in seconds
    uint256 public constant SEARCH_COOLDOWN = 60;
    /// @notice Tracks the last search timestamp for each user
    mapping(address => uint256) public lastSearchTime;

    /**
     * @notice Initializes the crafting system with necessary contract references
     * @param admin Address to get administrative permissions
     * @param _resources Address of the ResourceNFT1155 contract
     * @param _items Address of the ItemNFT721 contract
     */
    constructor(address admin, ResourceNFT1155 _resources, ItemNFT721 _items) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        resources = _resources;
        items = _items;
    }

    /**
     * @notice Allows users to search for resources with a cooldown restriction
     * @dev Generates 3 pseudo-random resource IDs and mints them to the caller
     * @dev Enforces a 60-second cooldown between searches per user
     */
    function search() external {
        require(block.timestamp - lastSearchTime[msg.sender] >= SEARCH_COOLDOWN, "Search is on cooldown for you");
        lastSearchTime[msg.sender] = block.timestamp;

        uint256[] memory ids = new uint256[](3);
        uint256[] memory amounts = new uint256[](3);

        for(uint256 i = 0; i < 3; i++) {
            ids[i] = uint(keccak256(abi.encodePacked(block.timestamp, msg.sender, randNonce)));
            randNonce++;
            amounts[i] = 1;
        }

        resources.mintBatch(msg.sender, ids, amounts);
    }

    /**
     * @notice Crafts an item by burning required resources according to recipes
     * @dev Resource IDs: 1-Wood, 2-Iron, 3-Gold, 4-Leather, 5-Stone, 6-Diamond
     * @param itemType The type of item to craft
     * 
     * Recipes:
     * - Type 0 (SABRE_OF_COSSACK): 3 Iron, 1 Wood, 1 Leather
     * - Type 1 (SHIELD_OF_GOLDEN_GATE): 2 Wood, 1 Gold, 1 Diamond
     * - Type 2 (ARMOR_OF_SICH): 4 Leather, 2 Iron, 1 Gold
     * - Type 3 (HELMET_OF_GRAND_PRINCE): 4 Iron, 2 Gold, 2 Diamond
     */
    function craft(uint256 itemType) external {
        uint256[] memory ids = new uint256[](3);
        uint256[] memory amounts = new uint256[](3);
        if(itemType == 0) {
            ids[0] = 2; 
            ids[1] = 1;
            ids[2] = 4;
            amounts[0] = 3;
            amounts[1] = 1;
            amounts[2] = 1;
        } else if(itemType == 1) {
            ids[0] = 1;
            ids[1] = 3;
            ids[2] = 6;
            amounts[0] = 2;
            amounts[1] = 1; 
            amounts[2] = 1; 
        } else if(itemType == 2) {
            ids[0] = 4;
            ids[1] = 2;
            ids[2] = 3;
            amounts[0] = 4;
            amounts[1] = 2;
            amounts[2] = 1;
        } else if(itemType == 3) {
            ids[0] = 2;
            ids[1] = 3; 
            ids[2] = 6;
            amounts[0] = 4;
            amounts[1] = 2;
            amounts[2] = 2;
        }

        for (uint256 i = 0; i < 3; i++) {
            uint256 balance = resources.balanceOf(msg.sender, ids[i]);
            require(balance >= amounts[i], "Not enough resources to craft");
        }

        resources.burnBatch(msg.sender, ids, amounts);
        items.mintTo(msg.sender, ItemNFT721.ItemType(itemType));
    }
}
