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
    ItemNFT721 public items;
    MagicToken public magic;

    struct Listing {
        address seller;
        uint256 price;
    }

    mapping(uint256 => Listing) public listings;

    event ItemListed(
        uint256 indexed tokenId,
        address indexed seller,
        uint256 price
    );
    event ItemDelisted(uint256 indexed tokenId);
    event ItemPurchased(
        uint256 indexed tokenId,
        address indexed seller,
        address purchaser,
        uint256 price
    );

    constructor(address admin, ItemNFT721 _items, MagicToken _magic) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        items = _items;
        magic = _magic;
    }

    function list(uint256 tokenId, uint256 price) external {
        require(items.ownerOf(tokenId) == msg.sender, "Marketplace: Not owner");
        
        require(price > 0, "Marketplace: Price must be > 0");
        
        require(listings[tokenId].price == 0, "Marketplace: Already listed");

        listings[tokenId] = Listing(msg.sender, price);

        emit ItemListed(tokenId, msg.sender, price);
    }

    function delist(uint256 tokenId) external {
        Listing storage l = listings[tokenId];
        
        require(l.price > 0, "Marketplace: Not listed");
        
        require(l.seller == msg.sender, "Marketplace: Not seller");

        delete listings[tokenId];

        emit ItemDelisted(tokenId);
    }

    function purchase(uint256 tokenId) external {
        Listing storage l = listings[tokenId];
        uint256 price = l.price;
        address seller = l.seller;

        require(price > 0, "Marketplace: Not listed");

        require(
            items.ownerOf(tokenId) == seller,
            "Marketplace: Seller no longer owns item"
        );

        delete listings[tokenId];

        items.burnItem(tokenId);

        magic.mint(seller, price);

        emit ItemPurchased(tokenId, seller, msg.sender, price);
    }
}