// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ItemNFT721} from "./ItemNFT721.sol";
import {MagicToken} from "./MagicToken.sol";

/**
 * @title Marketplace (Template)
 * @notice Minimal wiring only. No listings or purchase logic yet.
 *
 * TODO :
 * - Implement listing storage (tokenId => (seller, price)).
 * - Implement purchase:
 *   * (spec) burn item on sale and mint MagicToken to seller
 *   * or transfer then burn with a safe authorization flow
 */
contract Marketplace is AccessControl {
    /// @notice Reference to the ItemNFT721 contract containing tradeable items
    ItemNFT721 public items;
    /// @notice Reference to the MagicToken contract used as the marketplace currency
    MagicToken public magic;

    /**
     * @notice Represents an active item listing on the marketplace
     * @param seller Address of the account selling the item
     * @param price Amount of MagicToken required to purchase the item
     */
    struct Listing {
        address seller;
        uint256 price;
    }
    /**
    * @notice Maps item token IDs to their corresponding listing details
    */
    mapping(uint256 => Listing) public listings;

    /**
     * @notice Initializes the marketplace with necessary contract references
     * @param admin Address to be granted administrative permissions
     * @param _items Address of the ItemNFT721 contract
     * @param _magic Address of the MagicToken contract
     */
    constructor(address admin, ItemNFT721 _items, MagicToken _magic) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        items = _items;
        magic = _magic;
    }

    /**
     * @notice Lists an item for sale on the marketplace
     * @dev The caller must be the current owner of the token
     * @dev The item cannot already be listed
     * @param tokenId The ID of the item to list
     * @param price The sale price in MagicToken units
     */
    function list(uint256 tokenId, uint256 price) external {
        require(listings[tokenId].seller == address(0), "Specified item is already listed");
        require(items.ownerOf(tokenId) == msg.sender, "Only owner can sell");

        listings[tokenId] = Listing({seller: msg.sender, price: price});
    }

    /**
     * @notice Removes an item listing from the marketplace
     * @dev The caller must be the current owner of the token
     * @dev The item must be currently listed
     * @param tokenId The ID of the item to delist
     */
    function delist(uint256 tokenId) external {
        require(listings[tokenId].seller != address(0), "Specified item is not listed");
        require(items.ownerOf(tokenId) == msg.sender, "Only owner can unlist");

        delete listings[tokenId];
    }

    /**
     * @notice Purchases a listed item from the marketplace
     * @dev The item is transferred to the marketplace contract and then burned
     * @dev The seller receives MagicToken equivalent to the listing price
     * @dev The listing is automatically removed after purchase
     * @param tokenId The ID of the item to purchase
     */
    function purchase(uint256 tokenId) external {
        Listing memory listingToPurchase = listings[tokenId];
        require(listingToPurchase.seller != address(0), "Specified item is not listed");
        require(items.ownerOf(tokenId) == listingToPurchase.seller, "Item is already sold");
        
        items.transferFrom(listingToPurchase.seller, address(this), tokenId);
        items.burn(tokenId);
        
        magic.mint(listingToPurchase.seller, listingToPurchase.price);

        delete listings[tokenId];
    }
}
