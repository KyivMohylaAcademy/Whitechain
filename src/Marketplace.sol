// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ItemNFT721} from "./ItemNFT721.sol";
import {MagicToken} from "./MagicToken.sol";

/**
 * @title Marketplace
 * @notice Handles the trading of items for MagicToken in the Cossack Business game.
 * @dev Players can list items for sale and purchase them with MagicToken.
 */
contract Marketplace is AccessControl {
    ItemNFT721 public items;
    MagicToken public magic;

    /// @notice Structure to store listing information
    struct Listing {
        address seller;
        uint256 price;
        bool active;
    }

    /// @notice Mapping from tokenId to listing information
    mapping(uint256 => Listing) public listings;

    /// @notice Events
    event ItemListed(uint256 indexed tokenId, address indexed seller, uint256 price);
    event ItemDelisted(uint256 indexed tokenId, address indexed seller);
    event ItemPurchased(uint256 indexed tokenId, address indexed buyer, address indexed seller, uint256 price);

    constructor(address admin, ItemNFT721 _items, MagicToken _magic) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        items = _items;
        magic = _magic;
    }

    /**
     * @notice List an item for sale
     * @param tokenId The ID of the item to list
     * @param price The price in MagicToken
     */
    function list(uint256 tokenId, uint256 price) external {
        require(price > 0, "Marketplace: Price must be greater than 0");
        require(items.ownerOf(tokenId) == msg.sender, "Marketplace: Not the owner");
        require(!listings[tokenId].active, "Marketplace: Item already listed");
        
        // Transfer item to marketplace (this contract)
        items.transferFrom(msg.sender, address(this), tokenId);
        
        // Create listing
        listings[tokenId] = Listing({
            seller: msg.sender,
            price: price,
            active: true
        });
        
        emit ItemListed(tokenId, msg.sender, price);
    }

    /**
     * @notice Delist an item from sale
     * @param tokenId The ID of the item to delist
     */
    function delist(uint256 tokenId) external {
        Listing storage listing = listings[tokenId];
        require(listing.active, "Marketplace: Item not listed");
        require(listing.seller == msg.sender, "Marketplace: Not the seller");
        
        // Mark as inactive
        listing.active = false;
        
        // Transfer item back to seller
        items.transferFrom(address(this), msg.sender, tokenId);
        
        emit ItemDelisted(tokenId, msg.sender);
    }

    /**
     * @notice Purchase an item
     * @param tokenId The ID of the item to purchase
     */
    function purchase(uint256 tokenId) external {
        Listing storage listing = listings[tokenId];
        require(listing.active, "Marketplace: Item not for sale");
        require(msg.sender != listing.seller, "Marketplace: Cannot buy own item");
        
        uint256 price = listing.price;
        address seller = listing.seller;
        
        // Mark as inactive
        listing.active = false;
        
        // Burn the item
        items.burn(tokenId);
        
        // Mint MagicToken to seller
        magic.mint(seller, price);
        
        emit ItemPurchased(tokenId, msg.sender, seller, price);
    }

    /**
     * @notice Get listing information for a token
     * @param tokenId The ID of the item
     * @return seller The seller address
     * @return price The price in MagicToken
     * @return active Whether the listing is active
     */
    function getListing(uint256 tokenId) external view returns (address seller, uint256 price, bool active) {
        Listing memory listing = listings[tokenId];
        return (listing.seller, listing.price, listing.active);
    }

    /**
     * @notice Check if an item is listed for sale
     * @param tokenId The ID of the item
     * @return isListedNow True if the item is listed
     */
    function isListed(uint256 tokenId) external view returns (bool isListedNow) {
        return listings[tokenId].active;
    }
}
