// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
/**
 * @title ItemNFT721 (Template)
 * @notice Minimal ERC721 with role-gated mint. No metadata, no burn yet.
 *
 */
contract ItemNFT721 is ERC721, AccessControl, Ownable {
    /// @notice Role to mint new item tokens (assigned to CraftingSearch)
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    /// @notice Role to mint item tokens (assigned to CraftingSearch)
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");
    
    /// @notice Counter for unique token identifiers
    uint256 private nextId = 1;
    
    
    /**
     * @notice Maps each token with its category
     */
    mapping(uint256 => ItemType) public tokenToCategory;
    
    /**
     * @notice Sets up the item contract with admin privileges
     * @param admin Account that receives administrative permissions
     */
    constructor(address admin) ERC721("Cossack Items", "CITEM") Ownable(admin) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }
    
    /**
     * @notice Mints a new item token to address
     * @dev Access restricted to MINTER_ROLE holders (CraftingSearch contract)
     * @param to Address receiving the item
     * @param itemType Category of the item to craft
     * @return tokenId Identifier of the minted token
     */
    function mintTo(
        address to,
        ItemType itemType
    ) external onlyRole(MINTER_ROLE) returns (uint256) {
        //require(to != address(0), "Minting to zero address is forbidden");
        
        uint256 tokenId = nextId;
        nextId++;

        _safeMint(to, tokenId);
        tokenToCategory[tokenId] = itemType;
        
        return tokenId;
    }
    
    /**
     * @notice Burns an item token
     * @dev Access restricted to BURNER_ROLE holders (Marketplace contract). Executed when items are sold through the marketplace
     * @param tokenId Identifier of the token to burn
     */
    function burn(uint256 tokenId) external onlyRole(BURNER_ROLE) {
        //require(_ownerOf(tokenId) != address(0), "Token address cannot be 0");
        delete tokenToCategory[tokenId];
        _burn(tokenId);
    }
    
    /**
     * @notice Verifies interface compatibility
     * @param interfaceId The interface identifier to verify
     * @return bool indicating whether the interface is supported
     */
    function supportsInterface(
        bytes4 interfaceId
    ) public view override(ERC721, AccessControl) returns (bool) {
        return super.supportsInterface(interfaceId);
    }

    /**
     * @notice Available item categories
     */
    enum ItemType {
        SABRE_OF_COSSACK,        
        STAFF_OF_THE_ELDER,          
        ARMOR_OF_CHARAKTERNYK,   
        BATTLE_BRACELET      
    }
}
