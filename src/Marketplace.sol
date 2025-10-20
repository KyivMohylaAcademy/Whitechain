// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ItemNFT721} from "./ItemNFT721.sol";
import {MagicToken} from "./MagicToken.sol";

/**
 * @title Marketplace
 * @notice A contract for listing and purchasing items using MagicToken.
 * @dev Integrates with ItemNFT721 for item transfers and burning, and MagicToken for minting
 *      tokens to sellers. Only token owners can list items, and purchases require approval
 *      and valid listings. Uses AccessControl for role-based administration.
 */
contract Marketplace is AccessControl {
    /// @notice Reference to ItemNFT721 contract
    ItemNFT721 public items;

    /// @notice Reference to MagicToken contract
    MagicToken public magic;

    /// @notice Structure for storing listing details
    struct Listing {
        address seller;
        uint256 price;
    }

    /// @notice Maps tokenId to its listing details
    mapping(uint256 => Listing) public listings;

    /**
     * @notice Initializes the Marketplace contract
     * @param admin Address that will have DEFAULT_ADMIN_ROLE
     * @param _items Address of ItemNFT721 contract
     * @param _magic Address of MagicToken contract
     */
    constructor(address admin, ItemNFT721 _items, MagicToken _magic) {
        require(admin != address(0), "Admin address cannot be zero");
        require(address(_items) != address(0), "ItemNFT721 address cannot be zero");
        require(address(_magic) != address(0), "MagicToken address cannot be zero");

        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        items = _items;
        magic = _magic;
    }

    /**
     * @notice Lists an item for sale
     * @dev Only the owner of the token can list it. Requires approval to Marketplace.
     * @param tokenId ID of the item to list
     * @param price Price in MagicToken (must be greater than 0)
     */
    function list(uint256 tokenId, uint256 price) external {
        require(items.ownerOf(tokenId) == msg.sender, "Not token owner");
        require(price > 0, "Price must be greater than zero");
        require(items.getApproved(tokenId) == address(this), "Marketplace not approved");
        require(listings[tokenId].seller == address(0), "Item already listed");

        listings[tokenId] = Listing({
            seller: msg.sender,
            price: price
        });
    }

    /**
     * @notice Purchases a listed item
     * @dev Burns the item and mints MagicToken to the seller
     * @param tokenId ID of the item to purchase
     */
    function purchase(uint256 tokenId) external {
        Listing memory listing = listings[tokenId];
        require(listing.seller != address(0), "Item not listed");
        require(items.ownerOf(tokenId) == listing.seller, "Seller no longer owns item");
        require(items.getApproved(tokenId) == address(this), "Marketplace not approved");

        // Transfer item to this contract
        items.transferFrom(listing.seller, address(this), tokenId);

        // Burn the item
        items.burn(tokenId);

        // Mint MagicToken to seller
        magic.mint(listing.seller, listing.price);

        // Clean up listing
        delete listings[tokenId];
    }


    /**
     * @notice Checks if contract supports a specific interface
     * @param interfaceId Interface ID to check
     * @return True if interface is supported
     */
    function supportsInterface(
        bytes4 interfaceId
    ) public view override(AccessControl) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}
