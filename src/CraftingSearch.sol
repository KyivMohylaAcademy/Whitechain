// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ResourceNFT1155} from "./ResourceNFT1155.sol";
import {ItemNFT721} from "./ItemNFT721.sol";

/**
 * @title CraftingSearch
 * @notice Handles resource search and item crafting for the Cossack Business game.
 * @dev Players can search for resources every 60 seconds and craft items using recipes.
 */
contract CraftingSearch is AccessControl {
    ResourceNFT1155 public resources;
    ItemNFT721 public items;

    /// @notice Cooldown period for resource search in seconds
    uint256 public constant SEARCH_COOLDOWN = 60;
    
    /// @notice Number of resources found per search
    uint256 public constant RESOURCES_PER_SEARCH = 3;
    
    /// @notice Number of different resource types
    uint256 public constant RESOURCE_TYPES = 6;

    /// @notice Track last search time for each player
    mapping(address => uint256) public lastSearchTime;
    
    /// @notice Item type definitions
    uint256 public constant COSSACK_SABRE = 1;
    uint256 public constant ELDER_STAFF = 2;
    uint256 public constant CHARAKTERNYK_ARMOR = 3;
    uint256 public constant BATTLE_BRACELET = 4;

    /// @notice Recipe storage: itemType => (resourceIds, amounts)
    mapping(uint256 => uint256[]) public recipeResourceIds;
    mapping(uint256 => uint256[]) public recipeAmounts;

    /// @notice Events
    event ResourcesFound(address indexed player, uint256[] resourceIds, uint256[] amounts);
    event ItemCrafted(address indexed player, uint256 itemType, uint256 tokenId);

    constructor(address admin, ResourceNFT1155 _resources, ItemNFT721 _items) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        resources = _resources;
        items = _items;
        
        _initializeRecipes();
    }

    /**
     * @notice Initialize crafting recipes for all items
     * @dev Sets up the resource requirements for each craftable item
     */
    function _initializeRecipes() internal {
        // Cossack Sabre: 3×Iron + 1×Wood + 1×Leather
        recipeResourceIds[COSSACK_SABRE] = [2, 1, 4]; // IRON=2, WOOD=1, LEATHER=4
        recipeAmounts[COSSACK_SABRE] = [3, 1, 1];
        
        // Elder Staff: 2×Wood + 1×Gold + 1×Diamond
        recipeResourceIds[ELDER_STAFF] = [1, 3, 6]; // WOOD=1, GOLD=3, DIAMOND=6
        recipeAmounts[ELDER_STAFF] = [2, 1, 1];
        
        // Charakternyk Armor: 4×Leather + 2×Iron + 1×Gold
        recipeResourceIds[CHARAKTERNYK_ARMOR] = [4, 2, 3]; // LEATHER=4, IRON=2, GOLD=3
        recipeAmounts[CHARAKTERNYK_ARMOR] = [4, 2, 1];
        
        // Battle Bracelet: 4×Iron + 2×Gold + 2×Diamond
        recipeResourceIds[BATTLE_BRACELET] = [2, 3, 6]; // IRON=2, GOLD=3, DIAMOND=6
        recipeAmounts[BATTLE_BRACELET] = [4, 2, 2];
    }

    /**
     * @notice Search for resources with 60-second cooldown
     * @dev Generates 3 random resources and mints them to the player
     */
    function search() external {
        address player = msg.sender;
        
        // Check cooldown
        require(
            block.timestamp >= lastSearchTime[player] + SEARCH_COOLDOWN,
            "CraftingSearch: Search cooldown not expired"
        );
        
        // Update last search time
        lastSearchTime[player] = block.timestamp;
        
        // Generate 3 random resources
        uint256[] memory resourceIds = new uint256[](RESOURCES_PER_SEARCH);
        uint256[] memory amounts = new uint256[](RESOURCES_PER_SEARCH);
        
        for (uint256 i = 0; i < RESOURCES_PER_SEARCH; i++) {
            // Generate random resource ID (1-6)
            resourceIds[i] = (uint256(keccak256(abi.encodePacked(block.timestamp, block.difficulty, player, i))) % RESOURCE_TYPES) + 1;
            amounts[i] = 1;
        }
        
        // Mint resources to player
        resources.mintBatch(player, resourceIds, amounts);
        
        emit ResourcesFound(player, resourceIds, amounts);
    }

    /**
     * @notice Craft an item using required resources
     * @param itemType The type of item to craft (1-4)
     * @return tokenId The ID of the minted item
     */
    function craft(uint256 itemType) external returns (uint256 tokenId) {
        require(itemType >= 1 && itemType <= 4, "CraftingSearch: Invalid item type");
        
        address player = msg.sender;
        uint256[] memory requiredResourceIds = recipeResourceIds[itemType];
        uint256[] memory requiredAmounts = recipeAmounts[itemType];
        
        // Check if player has enough resources
        for (uint256 i = 0; i < requiredResourceIds.length; i++) {
            require(
                resources.balanceOf(player, requiredResourceIds[i]) >= requiredAmounts[i],
                "CraftingSearch: Insufficient resources"
            );
        }
        
        // Burn required resources
        resources.burnBatch(player, requiredResourceIds, requiredAmounts);
        
        // Mint item to player
        tokenId = items.mintTo(player);
        
        emit ItemCrafted(player, itemType, tokenId);
    }

    /**
     * @notice Get recipe for an item type
     * @param itemType The item type to get recipe for
     * @return resourceIds Array of required resource IDs
     * @return amounts Array of required resource amounts
     */
    function getRecipe(uint256 itemType) external view returns (uint256[] memory resourceIds, uint256[] memory amounts) {
        require(itemType >= 1 && itemType <= 4, "CraftingSearch: Invalid item type");
        return (recipeResourceIds[itemType], recipeAmounts[itemType]);
    }

    /**
     * @notice Check if player can search (cooldown expired)
     * @param player The player address to check
     * @return canSearchNow True if player can search now
     * @return timeRemaining Seconds remaining in cooldown
     */
    function canSearch(address player) external view returns (bool canSearchNow, uint256 timeRemaining) {
        if (block.timestamp >= lastSearchTime[player] + SEARCH_COOLDOWN) {
            return (true, 0);
        } else {
            timeRemaining = lastSearchTime[player] + SEARCH_COOLDOWN - block.timestamp;
            return (false, timeRemaining);
        }
    }
}
