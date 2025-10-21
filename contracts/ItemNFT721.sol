// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "./interfaces/IItemNFT721.sol";

/**
 * @title ItemNFT721
 * @notice Manages unique craftable items as ERC721 tokens
 * @dev Implements 2 mandatory item types: CossackSaber and ElderStaff
 * Only authorized contracts can mint or burn items
 */
contract ItemNFT721 is ERC721, ERC721URIStorage, AccessControl, IItemNFT721 {
    /// @notice Role identifier for contracts that can mint items
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    
    /// @notice Role identifier for contracts that can burn items
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");

    /// @notice Counter for token IDs
    uint256 private _tokenIdCounter;

    /// @notice Mapping from token ID to item type
    mapping(uint256 => ItemType) private _itemTypes;

    /// @notice Mapping from item type to metadata URI
    mapping(ItemType => string) private _itemTypeURIs;

    /**
     * @notice Initializes the contract
     * @dev Grants DEFAULT_ADMIN_ROLE to the deployer and sets item URIs
     */
    constructor() ERC721("Cossack Business Items", "CBI") {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        
        // Set URIs for each item type
        _itemTypeURIs[ItemType.CossackSaber] = "cossack-saber.json";
        _itemTypeURIs[ItemType.ElderStaff] = "elder-staff.json";
    }

    /**
     * @notice Mint a new item to a player
     * @dev Can only be called by addresses with MINTER_ROLE
     * @param to Address to mint the item to
     * @param itemType Type of item to mint
     * @return tokenId The ID of the newly minted item
     */
    function mint(address to, ItemType itemType) 
        external 
        override 
        onlyRole(MINTER_ROLE) 
        returns (uint256 tokenId) 
    {
        require(to != address(0), "ItemNFT721: mint to zero address");
        require(
            itemType == ItemType.CossackSaber || itemType == ItemType.ElderStaff,
            "ItemNFT721: invalid item type"
        );

        tokenId = _tokenIdCounter++;
        _itemTypes[tokenId] = itemType;
        
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, _itemTypeURIs[itemType]);
        
        emit ItemMinted(to, tokenId, itemType);
    }

    /**
     * @notice Burn an item from a player
     * @dev Can only be called by addresses with BURNER_ROLE
     * @param tokenId The ID of the item to burn
     */
    function burn(uint256 tokenId) external override onlyRole(BURNER_ROLE) {
        require(_ownerOf(tokenId) != address(0), "ItemNFT721: token does not exist");
        
        address owner = ownerOf(tokenId);
        ItemType itemType = _itemTypes[tokenId];
        
        _burn(tokenId);
        delete _itemTypes[tokenId];
        
        emit ItemBurned(owner, tokenId, itemType);
    }

    /**
     * @notice Get the item type of a specific token
     * @param tokenId The token ID to query
     * @return The ItemType of the token
     */
    function getItemType(uint256 tokenId) external view override returns (ItemType) {
        require(_ownerOf(tokenId) != address(0), "ItemNFT721: token does not exist");
        return _itemTypes[tokenId];
    }

    /**
     * @notice Get the total number of items minted
     * @return The current token ID counter
     */
    function totalSupply() external view override returns (uint256) {
        return _tokenIdCounter;
    }

    /**
     * @notice Get the token URI for a specific token
     * @param tokenId The token ID to query
     * @return The URI for the token metadata
     */
    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    /**
     * @notice Check if contract supports an interface
     * @param interfaceId Interface identifier
     * @return True if interface is supported
     */
    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721URIStorage, AccessControl)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
