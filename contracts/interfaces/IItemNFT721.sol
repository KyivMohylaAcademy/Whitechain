// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title IItemNFT721
 * @notice Interface for managing unique craftable items as ERC721 tokens
 * @dev Defines item types and minting/burning functionality
 */
interface IItemNFT721 {
    /**
     * @notice Enum representing the types of craftable items
     * @dev ItemType IDs: CossackSaber=0, ElderStaff=1
     */
    enum ItemType {
        CossackSaber,    // Шабля козака: 3× Iron, 1× Wood, 1× Leather
        ElderStaff       // Посох старійшини: 2× Wood, 1× Gold, 1× Diamond
    }

    /**
     * @notice Emitted when a new item is minted
     * @param to Address receiving the item
     * @param tokenId Unique identifier for the item
     * @param itemType Type of item minted
     */
    event ItemMinted(address indexed to, uint256 indexed tokenId, ItemType itemType);

    /**
     * @notice Emitted when an item is burned
     * @param from Address losing the item
     * @param tokenId Unique identifier for the burned item
     * @param itemType Type of item burned
     */
    event ItemBurned(address indexed from, uint256 indexed tokenId, ItemType itemType);

    /**
     * @notice Mint a new item to a player
     * @dev Can only be called by authorized contracts (Crafting)
     * @param to Address to mint the item to
     * @param itemType Type of item to mint
     * @return tokenId The ID of the newly minted item
     */
    function mint(address to, ItemType itemType) external returns (uint256 tokenId);

    /**
     * @notice Burn an item from a player
     * @dev Can only be called by authorized contracts (Marketplace)
     * @param tokenId The ID of the item to burn
     */
    function burn(uint256 tokenId) external;

    /**
     * @notice Get the item type of a specific token
     * @param tokenId The token ID to query
     * @return The ItemType of the token
     */
    function getItemType(uint256 tokenId) external view returns (ItemType);

    /**
     * @notice Get the total number of items minted
     * @return The current token ID counter
     */
    function totalSupply() external view returns (uint256);
}
