
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title ItemNFT721
 * @notice ERC721 contract for crafted items in the Cossack Business game.
 * @dev 
 * - Minting allowed only by CraftingSearch contract (MINTER_ROLE).
 * - Burning allowed only by Marketplace contract (BURNER_ROLE).
 */
contract ItemNFT721 is ERC721, AccessControl {

    /// @notice Role that allows crafting contracts to mint new items.
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE"); 

    /// @notice Role that allows the marketplace to burn sold items.
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE"); 

    /// @notice Auto-incrementing counter for minted item IDs.
    uint256 public nextId = 1;

    /**
     * @notice Initializes the contract and grants admin role.
     * @param admin The address to be assigned as DEFAULT_ADMIN_ROLE.
    */
    constructor(address admin) ERC721("Cossack Items", "CITEM") {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    /**
     * @notice Mints a new item NFT to a recipient.
     * @dev Only callable by CraftingSearch (MINTER_ROLE).
     * @param to The player address that receives the new item.
     * @return id The newly minted item ID.
     */
    function mintTo(address to) external onlyRole(MINTER_ROLE) returns (uint256 id) {
        id = nextId++;
        _safeMint(to, id);
    }

    /**
     * @notice Burns an item NFT.
     * @dev Only callable by Marketplace (BURNER_ROLE).
     * @param tokenId The ID of the item to burn.
     */
    function burn(uint256 tokenId) external onlyRole(BURNER_ROLE) {
        _burn(tokenId);
    }

    /**
     * @inheritdoc ERC721
     */
    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, AccessControl)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
