// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./IItemNFT721.sol";

/**
 * @title IMarketplace
 * @notice Interface for the marketplace where players sell items for tokens
 * @dev Handles item sales, burning NFTs, and minting tokens to sellers
 */
interface IMarketplace {
    /**
     * @notice Emitted when an item price is set
     * @param itemType Type of item
     * @param price Price in MagicTokens
     */
    event ItemPriceSet(IItemNFT721.ItemType itemType, uint256 price);

    /**
     * @notice Emitted when an item is sold
     * @param seller Address of the seller
     * @param buyer Address of the buyer
     * @param tokenId ID of the item sold
     * @param itemType Type of item sold
     * @param price Price paid in MagicTokens
     */
    event ItemSold(
        address indexed seller,
        address indexed buyer,
        uint256 indexed tokenId,
        IItemNFT721.ItemType itemType,
        uint256 price
    );

    /**
     * @notice Set the price for an item type
     * @dev Can only be called by the contract owner
     * @param itemType Type of item
     * @param price Price in MagicTokens (in wei units)
     */
    function setItemPrice(IItemNFT721.ItemType itemType, uint256 price) external;

    /**
     * @notice Sell an item to the marketplace
     * @dev Burns the item NFT and mints MagicTokens to the seller
     * @param tokenId ID of the item to sell
     */
    function sellItem(uint256 tokenId) external;

    /**
     * @notice Get the price of an item type
     * @param itemType Type of item
     * @return Price in MagicTokens (in wei units)
     */
    function getItemPrice(IItemNFT721.ItemType itemType) external view returns (uint256);
}
