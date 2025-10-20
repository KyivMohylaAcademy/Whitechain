// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ResourceNFT1155} from "./ResourceNFT1155.sol";
import {ItemNFT721} from "./ItemNFT721.sol";

/**
 * @title CraftingSearch
 * @notice A contract for managing resource searching and item crafting.
 * @dev Allows players to search for resources with a cooldown and craft items using predefined recipes.
 *      Integrates with ResourceNFT1155 for resource management and ItemNFT721 for item minting.
 */
contract CraftingSearch is AccessControl {
    /// @notice Reference to ResourceNFT1155 contract
    ResourceNFT1155 public resources;

    /// @notice Reference to ItemNFT721 contract
    ItemNFT721 public items;

    /// @notice Cooldown time between searches in seconds
    uint256 public constant SEARCH_COOLDOWN = 60;

    /// @notice Amount of resources given per search
    uint256 public constant RESOURCES_PER_SEARCH = 3;

    /// @notice Tracks last search time for each player
    mapping(address => uint256) public lastSearchTime;

    /// @notice Recipe structure: resource IDs and amounts needed
    struct Recipe {
        uint256[] resourceIds;
        uint256[] amounts;
    }

    /// @notice Maps item type to its recipe
    mapping(uint256 => Recipe) private recipes;


    /**
     * @notice Initializes the CraftingSearch contract and defines recipes
     * @param admin Address that will have DEFAULT_ADMIN_ROLE
     * @param _resources Address of ResourceNFT1155 contract
     * @param _items Address of ItemNFT721 contract
     */
    constructor(
        address admin,
        ResourceNFT1155 _resources,
        ItemNFT721 _items
    ) {
        require(admin != address(0), "Admin address cannot be zero");
        require(
            address(_resources) != address(0),
            "ResourceNFT1155 address cannot be zero"
        );
        require(
            address(_items) != address(0),
            "ItemNFT721 address cannot be zero"
        );

        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        resources = _resources;
        items = _items;

        _initializeRecipes();
    }

    /**
     * @notice Initializes all item recipes
     * @dev Called in constructor to set up recipes for all 4 items
     */
    function _initializeRecipes() private {
        // Cossack Sabre: 3xIron + 1xWood + 1xLeather (itemType 0)
        {
            uint256[] memory ids = new uint256[](3);
            ids[0] = 2; // Iron
            ids[1] = 1; // Wood
            ids[2] = 4; // Leather

            uint256[] memory amounts = new uint256[](3);
            amounts[0] = 3; // 3xIron
            amounts[1] = 1; // 1xWood
            amounts[2] = 1; // 1xLeather

            recipes[0].resourceIds = ids;
            recipes[0].amounts = amounts;
        }

        // Elder Staff: 2xWood + 1xGold + 1xDiamond (itemType 1)
        {
            uint256[] memory ids = new uint256[](3);
            ids[0] = 1; // Wood
            ids[1] = 3; // Gold
            ids[2] = 6; // Diamond

            uint256[] memory amounts = new uint256[](3);
            amounts[0] = 2; // 2xWood
            amounts[1] = 1; // 1xGold
            amounts[2] = 1; // 1xDiamond

            recipes[1].resourceIds = ids;
            recipes[1].amounts = amounts;
        }

        // Charakternyk Armor: 4xLeather + 2xIron + 1xGold (itemType 2)
        {
            uint256[] memory ids = new uint256[](3);
            ids[0] = 4; // Leather
            ids[1] = 2; // Iron
            ids[2] = 3; // Gold

            uint256[] memory amounts = new uint256[](3);
            amounts[0] = 4; // 4xLeather
            amounts[1] = 2; // 2xIron
            amounts[2] = 1; // 1xGold

            recipes[2].resourceIds = ids;
            recipes[2].amounts = amounts;
        }

        // Battle Bracelet: 4xIron + 2xGold + 2xDiamond (itemType 3)
        {
            uint256[] memory ids = new uint256[](3);
            ids[0] = 2; // Iron
            ids[1] = 3; // Gold
            ids[2] = 6; // Diamond

            uint256[] memory amounts = new uint256[](3);
            amounts[0] = 4; // 4xIron
            amounts[1] = 2; // 2xGold
            amounts[2] = 2; // 2xDiamond

            recipes[3].resourceIds = ids;
            recipes[3].amounts = amounts;
        }
    }

    /**
     * @notice Searches for resources
     * @dev Player can search once every 60 seconds. Returns 3 random resources.
     */
    function search() external {
        require(canSearch(msg.sender), "Search cooldown not met");

        lastSearchTime[msg.sender] = block.timestamp;

        uint256[] memory resourceIds = new uint256[](RESOURCES_PER_SEARCH);
        uint256[] memory amounts = new uint256[](RESOURCES_PER_SEARCH);

        for (uint256 i = 0; i < RESOURCES_PER_SEARCH; i++) {
            resourceIds[i] =
                (uint256(
                    keccak256(
                        abi.encodePacked(
                            block.timestamp,
                            block.prevrandao,
                            msg.sender,
                            i
                        )
                    )
                ) % 6) +
                1;
            amounts[i] = 1;
        }

        resources.mintBatch(msg.sender, resourceIds, amounts);

    }

    /**
     * @notice Crafts an item from resources
     * @dev Burns required resources and mints the corresponding item NFT.
     * Player must have all required resources.
     * @param itemType Type of item to craft (0-3)
     * @return tokenId ID of the crafted item
     */
    function craft(uint256 itemType) external returns (uint256) {
        require(itemType < 4, "Invalid item type");

        Recipe storage recipe = recipes[itemType];

        for (uint256 i = 0; i < recipe.resourceIds.length; i++) {
            uint256 playerBalance = resources.balanceOf(
                msg.sender,
                recipe.resourceIds[i]
            );
            require(
                playerBalance >= recipe.amounts[i],
                "Insufficient resources"
            );
        }

        resources.burnBatch(msg.sender, recipe.resourceIds, recipe.amounts);

        uint256 tokenId = items.mintTo(
            msg.sender,
            ItemNFT721.ItemType(itemType)
        );


        return tokenId;
    }

    /**
     * @notice Checks if player can search (cooldown elapsed)
     * @param player Address of the player
     * @return True if player can search
     */
    function canSearch(address player) private view returns (bool) {
        return
            block.timestamp >= lastSearchTime[player] + SEARCH_COOLDOWN;
    }

}