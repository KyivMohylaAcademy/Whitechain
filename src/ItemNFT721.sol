// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title ItemNFT721
 * @notice ERC721 contract for crafted items (Cossack Sabre, Elder Staff, etc.).
 * @dev Only CraftingSearch can mint items. Only Marketplace can burn items via BURNER_ROLE.
 * Items are burned on Marketplace purchase, not by direct user action.
 */
contract ItemNFT721 is ERC721, AccessControl, Ownable {
    /// @notice Role for minting items (granted to CraftingSearch)
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");

    /// @notice Role for burning items (granted to Marketplace)
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");

    /// @notice Counter for generating unique token IDs
    uint256 private nextId = 1;

    /// @notice Item type enumeration
    enum ItemType {
        COSSACK_SABRE, // 0
        ELDER_STAFF, // 1
        CHARAKTERNYK_ARMOR, // 2
        BATTLE_BRACELET // 3
    }

    /**
     * @notice Maps token ID to its item type
     */
    mapping(uint256 => ItemType) public tokenItemType;

    /**
     * @notice Initializes the ItemNFT721 contract
     * @param admin Address that will have DEFAULT_ADMIN_ROLE
     */
    constructor(address admin) ERC721("Cossack Items", "CITEM") Ownable(admin) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    /**
     * @notice Mints a new item NFT to a specified address
     * @dev Only callable by addresses with MINTER_ROLE (CraftingSearch contract)
     * @param to Recipient address
     * @param itemType Type of item being minted
     * @return tokenId The ID of the newly minted token
     */
    function mintTo(
        address to,
        ItemType itemType
    ) external onlyRole(MINTER_ROLE) returns (uint256) {
        require(to != address(0), "Cannot mint to zero address");

        uint256 tokenId = nextId++;
        _safeMint(to, tokenId);
        tokenItemType[tokenId] = itemType;

        return tokenId;
    }

    /**
     * @notice Burns an item NFT
     * @dev Only callable by addresses with BURNER_ROLE (Marketplace contract)
     * Called when an item is purchased on the marketplace
     * @param tokenId ID of the token to burn
     */
    function burn(uint256 tokenId) external onlyRole(BURNER_ROLE) {
        require(_ownerOf(tokenId) != address(0), "Token does not exist");

        delete tokenItemType[tokenId];

        _burn(tokenId);
    }



    /**
     * @notice Checks if contract supports a specific interface
     * @param interfaceId Interface ID to check
     * @return True if interface is supported
     */
    function supportsInterface(
        bytes4 interfaceId
    ) public view override(ERC721, AccessControl) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}