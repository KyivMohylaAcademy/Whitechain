// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "./interfaces/IResourceNFT1155.sol";

/**
 * @title ResourceNFT1155
 * @notice Manages game resources as ERC1155 tokens
 * @dev Implements 6 resource types: Wood, Iron, Gold, Leather, Stone, Diamond
 * Only authorized contracts (Crafting) can mint or burn resources
 */
contract ResourceNFT1155 is ERC1155, AccessControl, IResourceNFT1155 {
    /// @notice Role identifier for contracts that can mint resources
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    
    /// @notice Role identifier for contracts that can burn resources
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");

    /// @notice Mapping of resource types to their metadata URIs
    mapping(uint256 => string) private _resourceURIs;

    /**
     * @notice Initializes the contract with base URI
     * @dev Grants DEFAULT_ADMIN_ROLE to the deployer
     * @param baseURI Base URI for token metadata
     */
    constructor(string memory baseURI) ERC1155(baseURI) {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        
        // Set URIs for each resource type
        _resourceURIs[uint256(ResourceType.Wood)] = "wood.json";
        _resourceURIs[uint256(ResourceType.Iron)] = "iron.json";
        _resourceURIs[uint256(ResourceType.Gold)] = "gold.json";
        _resourceURIs[uint256(ResourceType.Leather)] = "leather.json";
        _resourceURIs[uint256(ResourceType.Stone)] = "stone.json";
        _resourceURIs[uint256(ResourceType.Diamond)] = "diamond.json";
    }

    /**
     * @notice Mint resources to a player
     * @dev Can only be called by addresses with MINTER_ROLE
     * @param to Address to mint resources to
     * @param resourceType Type of resource to mint
     * @param amount Amount of resources to mint
     */
    function mint(
        address to,
        ResourceType resourceType,
        uint256 amount
    ) external override onlyRole(MINTER_ROLE) {
        require(to != address(0), "ResourceNFT1155: mint to zero address");
        require(amount > 0, "ResourceNFT1155: amount must be greater than zero");
        require(uint256(resourceType) <= uint256(ResourceType.Diamond), "ResourceNFT1155: invalid resource type");

        _mint(to, uint256(resourceType), amount, "");
        emit ResourceMinted(to, resourceType, amount);
    }

    /**
     * @notice Burn resources from a player
     * @dev Can only be called by addresses with BURNER_ROLE
     * @param from Address to burn resources from
     * @param resourceType Type of resource to burn
     * @param amount Amount of resources to burn
     */
    function burn(
        address from,
        ResourceType resourceType,
        uint256 amount
    ) external override onlyRole(BURNER_ROLE) {
        require(from != address(0), "ResourceNFT1155: burn from zero address");
        require(amount > 0, "ResourceNFT1155: amount must be greater than zero");
        require(uint256(resourceType) <= uint256(ResourceType.Diamond), "ResourceNFT1155: invalid resource type");

        _burn(from, uint256(resourceType), amount);
        emit ResourceBurned(from, resourceType, amount);
    }

    /**
     * @notice Get the URI for a specific resource type
     * @param tokenId The resource type to query (0-5)
     * @return The metadata URI for the resource
     */
    function uri(uint256 tokenId) public view override(ERC1155, IResourceNFT1155) returns (string memory) {
        require(tokenId <= uint256(ResourceType.Diamond), "ResourceNFT1155: invalid token id");
        return string(abi.encodePacked(super.uri(tokenId), _resourceURIs[tokenId]));
    }

    /**
     * @notice Check if contract supports an interface
     * @param interfaceId Interface identifier
     * @return True if interface is supported
     */
    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC1155, AccessControl)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
