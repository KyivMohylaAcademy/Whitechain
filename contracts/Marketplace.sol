// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "./interfaces/IMarketplace.sol";
import "./interfaces/IItemNFT721.sol";
import "./interfaces/IMagicToken.sol";

/**
 * @title Marketplace
 * @notice Marketplace where players can sell items for MagicTokens
 * @dev When an item is sold, it is burned and MagicTokens are minted to the seller
 */
contract Marketplace is Ownable, IMarketplace {
    /// @notice ItemNFT721 contract reference
    IItemNFT721 public immutable itemNFT;
    
    /// @notice MagicToken contract reference
    IMagicToken public immutable magicToken;

    /// @notice Mapping from item type to its price in MagicTokens
    mapping(IItemNFT721.ItemType => uint256) private _itemPrices;

    /**
     * @notice Initializes the Marketplace contract
     * @param _itemNFT Address of the ItemNFT721 contract
     * @param _magicToken Address of the MagicToken contract
     */
    constructor(address _itemNFT, address _magicToken) Ownable(msg.sender) {
        require(_itemNFT != address(0), "Marketplace: invalid item NFT address");
        require(_magicToken != address(0), "Marketplace: invalid magic token address");
        
        itemNFT = IItemNFT721(_itemNFT);
        magicToken = IMagicToken(_magicToken);

        // Set default prices (in wei, 1 MAGIC = 10^18 wei)
        _itemPrices[IItemNFT721.ItemType.CossackSaber] = 100 ether; // 100 MAGIC
        _itemPrices[IItemNFT721.ItemType.ElderStaff] = 150 ether;   // 150 MAGIC
    }

    /**
     * @notice Set the price for an item type
     * @dev Can only be called by the contract owner
     * @param itemType Type of item
     * @param price Price in MagicTokens (in wei units)
     */
    function setItemPrice(IItemNFT721.ItemType itemType, uint256 price) 
        external 
        override 
        onlyOwner 
    {
        require(price > 0, "Marketplace: price must be greater than zero");
        require(
            itemType == IItemNFT721.ItemType.CossackSaber || 
            itemType == IItemNFT721.ItemType.ElderStaff,
            "Marketplace: invalid item type"
        );

        _itemPrices[itemType] = price;
        emit ItemPriceSet(itemType, price);
    }

    /**
     * @notice Sell an item to the marketplace
     * @dev Burns the item NFT and mints MagicTokens to the seller
     * Player must approve this contract to transfer their NFT before calling
     * @param tokenId ID of the item to sell
     */
    function sellItem(uint256 tokenId) external override {
        // Verify ownership
        address seller = IERC721(address(itemNFT)).ownerOf(tokenId);
        require(seller == msg.sender, "Marketplace: caller is not the owner");

        // Get item type and price
        IItemNFT721.ItemType itemType = itemNFT.getItemType(tokenId);
        uint256 price = _itemPrices[itemType];
        require(price > 0, "Marketplace: item price not set");

        // Burn the item NFT
        itemNFT.burn(tokenId);

        // Mint MagicTokens to the seller
        magicToken.mint(seller, price);

        emit ItemSold(seller, address(this), tokenId, itemType, price);
    }

    /**
     * @notice Get the price of an item type
     * @param itemType Type of item
     * @return Price in MagicTokens (in wei units)
     */
    function getItemPrice(IItemNFT721.ItemType itemType) 
        external 
        view 
        override 
        returns (uint256) 
    {
        return _itemPrices[itemType];
    }
}
