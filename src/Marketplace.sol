
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ItemNFT721} from "./ItemNFT721.sol";
import {MagicToken} from "./MagicToken.sol";

/**
 * @title Marketplace
 * @notice Handles listing and sale of crafted items for MagicToken.
 * @dev 
 * - Players can list their ItemNFT721 tokens for sale.
 * - On purchase, the item is burned and MagicToken is minted to the seller.
 * - Buyers do not pay directly with MagicToken; tokens are newly minted on sale completion.
 */
contract Marketplace is AccessControl {

    /// @notice Represents a listed item with its seller and price.
    struct Listing { 
        address seller; 
        uint256 price; 
    }

    /// @notice Reference to the ItemNFT721 contract.
    ItemNFT721 public immutable items;

    /// @notice Reference to the MagicToken contract.
    MagicToken public immutable magic;

    /// @notice Mapping of token IDs to active listings.
    mapping(uint256 => Listing) public listings;

    /// @notice Emitted when an item is listed for sale.
    /// @param tokenId ID of the listed item.
    /// @param seller Address of the item owner.
    /// @param price Sale price in MagicToken units.
    event Listed(uint256 indexed tokenId, address indexed seller, uint256 price);

    /// @notice Emitted when an item is delisted.
    /// @param tokenId ID of the item removed from sale.
    event Delisted(uint256 indexed tokenId);

    /// @notice Emitted when a purchase is completed.
    /// @param tokenId ID of the purchased item.
    /// @param buyer Address of the buyer.
    /// @param seller Address of the seller who receives MagicToken.
    /// @param price Sale price paid to the seller.
    event Purchased(uint256 indexed tokenId, address indexed buyer, address indexed seller, uint256 price);

    /**
     * @notice Initializes the marketplace with contract references and sets admin.
     * @param admin Address that receives DEFAULT_ADMIN_ROLE.
     * @param _items Deployed ItemNFT721 contract.
     * @param _magic Deployed MagicToken contract.
     */
    constructor(address admin, ItemNFT721 _items, MagicToken _magic) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        items = _items;
        magic = _magic;
    }

    /**
     * @notice Lists an owned item for sale at a specified price.
     * @dev Only callable by the owner of the token.
     * Emits a {Listed} event on success.
     * @param tokenId The ID of the item to list.
     * @param price The sale price in MagicToken units.
     */
    function list(uint256 tokenId, uint256 price) external {
        require(items.ownerOf(tokenId) == msg.sender, "Not owner");
        require(price > 0, "Price=0");
        listings[tokenId] = Listing({seller: msg.sender, price: price});
        emit Listed(tokenId, msg.sender, price);
    }

    /**
     * @notice Cancels an active listing.
     * @dev Only the original seller can delist their item.
     * Emits a {Delisted} event.
     * @param tokenId The ID of the item to delist.
     */
    function delist(uint256 tokenId) external {
        Listing memory l = listings[tokenId];
        require(l.seller != address(0), "Not listed");
        require(l.seller == msg.sender, "Not seller");
        delete listings[tokenId];
        emit Delisted(tokenId);
    }

    /**
     * @notice Purchases a listed item.
     * @dev 
     * - The listed item is burned from the seller's wallet.
     * - MagicToken is minted to the seller.
     * - Buyer address is recorded in event logs but does not pay directly.
     * Emits a {Purchased} event.
     * @param tokenId The ID of the item to purchase.
     */
    function purchase(uint256 tokenId) external {
        Listing memory l = listings[tokenId];
        require(l.seller != address(0), "Not listed");
        require(items.ownerOf(tokenId) == l.seller, "Ownership changed");

        // Burn item and mint reward to seller
        items.burn(tokenId);
        magic.mint(l.seller, l.price);

        delete listings[tokenId];
        emit Purchased(tokenId, msg.sender, l.seller, l.price);
    }
}
