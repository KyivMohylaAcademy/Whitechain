// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ItemNFT721} from "./ItemNFT721.sol";
import {MagicToken} from "./MagicToken.sol";

/**
 * @notice Simple marketplace that allows listing ERC721 items for sale and
 *         mints MagicToken (ERC20) to the seller on successful purchase.
 *
 * @dev The contract stores listings as `tokenId => Listing(seller, price)`.
 *      On `purchase`, the item is burned (requires `BURNER_ROLE` on ItemNFT721)
 *      and `MagicToken.mint` is called to reward the seller (requires
 *      MARKET_ROLE on MagicToken). The deploy script grants these roles.
 */
/// Minimal ReentrancyGuard (local copy) to avoid external import in tests
abstract contract _ReentrancyGuard {
    uint256 private _status;
    constructor() { _status = 1; }

    modifier nonReentrant() {
        _nonReentrantBefore();
        _;
        _nonReentrantAfter();
    }

    function _nonReentrantBefore() private {
        require(_status == 1, "ReentrancyGuard: reentrant call");
        _status = 2;
    }

    function _nonReentrantAfter() private {
        _status = 1;
    }
}

contract Marketplace is AccessControl, _ReentrancyGuard {
    ItemNFT721 public items;
    MagicToken public magic;

    struct Listing {
        address seller;
        uint256 price;
    }

    mapping(uint256 => Listing) public listings; // tokenId => listing

    event Listed(address indexed seller, uint256 indexed tokenId, uint256 price);
    event Delisted(address indexed seller, uint256 indexed tokenId);
    event Purchased(address indexed buyer, address indexed seller, uint256 indexed tokenId, uint256 price);

    constructor(address admin, ItemNFT721 _items, MagicToken _magic) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        items = _items;
        magic = _magic;
    }

    /**
     * @notice List an owned `tokenId` for sale at `price`.
     * @param tokenId The ERC721 token id to list.
     * @param price The amount of MAGIC tokens the seller expects on sale.
     * @dev Caller must be the owner of `tokenId` in `ItemNFT721` and `price` must be > 0.
     */
    function list(uint256 tokenId, uint256 price) external {
        require(price > 0, "Marketplace: price>0");
        require(items.ownerOf(tokenId) == msg.sender, "Marketplace: not owner");
        listings[tokenId] = Listing({seller: msg.sender, price: price});
        emit Listed(msg.sender, tokenId, price);
    }

    /**
     * @notice Remove an active listing for `tokenId`.
     * @param tokenId The token id to delist.
     * @dev Only the original seller can delist.
     */
    function delist(uint256 tokenId) external {
        Listing memory l = listings[tokenId];
        require(l.seller != address(0), "Marketplace: not listed");
        require(l.seller == msg.sender, "Marketplace: not seller");
        delete listings[tokenId];
        emit Delisted(msg.sender, tokenId);
    }

    /**
     * @notice Purchase a listed `tokenId`.
     * @param tokenId The token id to purchase.
     * @dev Validates listing exists and that buyer is not the seller. Burns the
     *      item via `ItemNFT721.burn` and mints `MAGIC` tokens to the seller.
     */
    function purchase(uint256 tokenId) external nonReentrant {
        Listing memory l = listings[tokenId];
        require(l.seller != address(0), "Marketplace: not listed");
        require(l.seller != msg.sender, "Marketplace: cannot buy own listing");

        uint256 price = l.price;

        require(items.ownerOf(tokenId) == l.seller, "Marketplace: seller no longer owner");

        delete listings[tokenId];

        items.burn(tokenId);

        magic.mint(l.seller, price);

        emit Purchased(msg.sender, l.seller, tokenId, price);
    }
}
