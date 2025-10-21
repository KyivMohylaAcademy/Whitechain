// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";
import "./interfaces/ICrafting.sol";
import "./interfaces/IResourceNFT1155.sol";
import "./interfaces/IItemNFT721.sol";

/**
 * @title Crafting
 * @notice Manages resource searching and item crafting mechanics
 * @dev Players can search for resources every 60 seconds and craft items using recipes
 */
contract Crafting is Ownable, ICrafting {
    /// @notice ResourceNFT1155 contract reference
    IResourceNFT1155 public immutable resourceNFT;
    
    /// @notice ItemNFT721 contract reference
    IItemNFT721 public immutable itemNFT;

    /// @notice Cooldown period between resource searches (60 seconds)
    uint256 public constant SEARCH_COOLDOWN = 60 seconds;

    /// @notice Number of resources generated per search
    uint256 public constant RESOURCES_PER_SEARCH = 3;

    /// @notice Mapping from player address to their last search timestamp
    mapping(address => uint256) private _lastSearchTime;

    /**
     * @notice Initializes the Crafting contract
     * @param _resourceNFT Address of the ResourceNFT1155 contract
     * @param _itemNFT Address of the ItemNFT721 contract
     */
    constructor(address _resourceNFT, address _itemNFT) Ownable(msg.sender) {
        require(_resourceNFT != address(0), "Crafting: invalid resource NFT address");
        require(_itemNFT != address(0), "Crafting: invalid item NFT address");
        
        resourceNFT = IResourceNFT1155(_resourceNFT);
        itemNFT = IItemNFT721(_itemNFT);
    }

    /**
     * @notice Search for resources (can be called once every 60 seconds)
     * @dev Generates 3 random resources and mints them to the player
     */
    function searchResources() external override {
        require(canSearch(msg.sender), "Crafting: search on cooldown");

        _lastSearchTime[msg.sender] = block.timestamp;

        // Generate 3 random resources
        IResourceNFT1155.ResourceType[] memory resources = new IResourceNFT1155.ResourceType[](RESOURCES_PER_SEARCH);
        
        for (uint256 i = 0; i < RESOURCES_PER_SEARCH; i++) {
            // Generate pseudo-random resource type (0-5)
            uint256 randomValue = uint256(
                keccak256(abi.encodePacked(block.timestamp, block.difficulty, msg.sender, i))
            ) % 6;
            
            resources[i] = IResourceNFT1155.ResourceType(randomValue);
            resourceNFT.mint(msg.sender, resources[i], 1);
        }

        emit ResourcesSearched(msg.sender, resources);
    }

    /**
     * @notice Craft a Cossack Saber (3× Iron, 1× Wood, 1× Leather)
     * @dev Burns the required resources and mints the item
     */
    function craftCossackSaber() external override {
        // Burn required resources
        resourceNFT.burn(msg.sender, IResourceNFT1155.ResourceType.Iron, 3);
        resourceNFT.burn(msg.sender, IResourceNFT1155.ResourceType.Wood, 1);
        resourceNFT.burn(msg.sender, IResourceNFT1155.ResourceType.Leather, 1);

        // Mint the item
        uint256 tokenId = itemNFT.mint(msg.sender, IItemNFT721.ItemType.CossackSaber);
        
        emit ItemCrafted(msg.sender, IItemNFT721.ItemType.CossackSaber, tokenId);
    }

    /**
     * @notice Craft an Elder Staff (2× Wood, 1× Gold, 1× Diamond)
     * @dev Burns the required resources and mints the item
     */
    function craftElderStaff() external override {
        // Burn required resources
        resourceNFT.burn(msg.sender, IResourceNFT1155.ResourceType.Wood, 2);
        resourceNFT.burn(msg.sender, IResourceNFT1155.ResourceType.Gold, 1);
        resourceNFT.burn(msg.sender, IResourceNFT1155.ResourceType.Diamond, 1);

        // Mint the item
        uint256 tokenId = itemNFT.mint(msg.sender, IItemNFT721.ItemType.ElderStaff);
        
        emit ItemCrafted(msg.sender, IItemNFT721.ItemType.ElderStaff, tokenId);
    }

    /**
     * @notice Get the timestamp when a player can next search for resources
     * @param player Address of the player
     * @return Timestamp when the next search is available
     */
    function getNextSearchTime(address player) external view override returns (uint256) {
        uint256 lastSearch = _lastSearchTime[player];
        if (lastSearch == 0) {
            return 0; // Can search immediately
        }
        return lastSearch + SEARCH_COOLDOWN;
    }

    /**
     * @notice Check if a player can currently search for resources
     * @param player Address of the player
     * @return True if the player can search
     */
    function canSearch(address player) public view override returns (bool) {
        uint256 lastSearch = _lastSearchTime[player];
        if (lastSearch == 0) {
            return true; // First search
        }
        return block.timestamp >= lastSearch + SEARCH_COOLDOWN;
    }
}
