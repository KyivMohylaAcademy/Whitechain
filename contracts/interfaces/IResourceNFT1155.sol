// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title IResourceNFT1155
 * @notice Interface for managing game resources as ERC1155 tokens
 * @dev Defines the resource types and minting functionality
 */
interface IResourceNFT1155 {
    /**
     * @notice Enum representing the types of resources available in the game
     * @dev Resource IDs: Wood=0, Iron=1, Gold=2, Leather=3, Stone=4, Diamond=5
     */
    enum ResourceType {
        Wood,
        Iron,
        Gold,
        Leather,
        Stone,
        Diamond
    }

    /**
     * @notice Emitted when resources are minted to a player
     * @param to Address receiving the resources
     * @param resourceType Type of resource minted
     * @param amount Amount of resources minted
     */
    event ResourceMinted(address indexed to, ResourceType resourceType, uint256 amount);

    /**
     * @notice Emitted when resources are burned from a player
     * @param from Address losing the resources
     * @param resourceType Type of resource burned
     * @param amount Amount of resources burned
     */
    event ResourceBurned(address indexed from, ResourceType resourceType, uint256 amount);

    /**
     * @notice Mint resources to a player
     * @dev Can only be called by authorized contracts (Crafting)
     * @param to Address to mint resources to
     * @param resourceType Type of resource to mint
     * @param amount Amount of resources to mint
     */
    function mint(address to, ResourceType resourceType, uint256 amount) external;

    /**
     * @notice Burn resources from a player
     * @dev Can only be called by authorized contracts (Crafting)
     * @param from Address to burn resources from
     * @param resourceType Type of resource to burn
     * @param amount Amount of resources to burn
     */
    function burn(address from, ResourceType resourceType, uint256 amount) external;

    /**
     * @notice Get the URI for a specific resource type
     * @param resourceType The resource type to query
     * @return The metadata URI for the resource
     */
    function uri(uint256 resourceType) external view returns (string memory);
}
