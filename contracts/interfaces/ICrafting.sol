// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./IResourceNFT1155.sol";
import "./IItemNFT721.sol";

/**
 * @title ICrafting
 * @notice Interface for resource searching and item crafting mechanics
 * @dev Handles resource generation and item creation through crafting recipes
 */
interface ICrafting {
    /**
     * @notice Emitted when a player searches for resources
     * @param player Address of the player
     * @param resources Array of resource types found
     */
    event ResourcesSearched(address indexed player, IResourceNFT1155.ResourceType[] resources);

    /**
     * @notice Emitted when an item is crafted
     * @param player Address of the player
     * @param itemType Type of item crafted
     * @param tokenId ID of the newly crafted item
     */
    event ItemCrafted(address indexed player, IItemNFT721.ItemType itemType, uint256 tokenId);

    /**
     * @notice Search for resources (can be called once every 60 seconds)
     * @dev Generates 3 random resources and mints them to the player
     */
    function searchResources() external;

    /**
     * @notice Craft a Cossack Saber (3× Iron, 1× Wood, 1× Leather)
     * @dev Burns the required resources and mints the item
     */
    function craftCossackSaber() external;

    /**
     * @notice Craft an Elder Staff (2× Wood, 1× Gold, 1× Diamond)
     * @dev Burns the required resources and mints the item
     */
    function craftElderStaff() external;

    /**
     * @notice Get the timestamp when a player can next search for resources
     * @param player Address of the player
     * @return Timestamp when the next search is available
     */
    function getNextSearchTime(address player) external view returns (uint256);

    /**
     * @notice Check if a player can currently search for resources
     * @param player Address of the player
     * @return True if the player can search
     */
    function canSearch(address player) external view returns (bool);
}
