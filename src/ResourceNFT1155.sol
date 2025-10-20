// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC1155} from "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title ResourceNFT1155 (Template)
 * @notice Minimal ERC1155 with roles. Ready for search/craft flows.
 *
 */
contract ResourceNFT1155 is ERC1155, AccessControl {
    /// @notice Role to mint new resource tokens (assigned to CraftingSearch)
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    /// @notice Role to mint resource tokens (assigned to CraftingSearch)
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");
    
    /// @notice Identifier for Wood resource
    uint256 public constant WOOD = 1;
    /// @notice Identifier for Iron resource
    uint256 public constant IRON = 2;
    /// @notice Identifier for Gold resource
    uint256 public constant GOLD = 3;
    /// @notice Identifier for Leather resource
    uint256 public constant LEATHER = 4;
    /// @notice Identifier for Stone resource
    uint256 public constant STONE = 5;
    /// @notice Identifier for Diamond resource
    uint256 public constant DIAMOND = 6;
    
    /**
     * @notice Sets up the resource contract with admin privileges
     * @param admin Account that receives administrative permissions
     */
    constructor(address admin) ERC1155("") {
        require(admin != address(0), "Admin address must not be zero");
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }
    
    /**
     * @notice Mints multiple resource tokens in a single transaction
     * @dev Restricted to accounts holding MINTER_ROLE (CraftingSearch)
     * @param to Address receiving the minted resources
     * @param ids Resource identifiers to be minted
     * @param amounts Quantities for each resource
     */
    function mintBatch(
        address to,
        uint256[] calldata ids,
        uint256[] calldata amounts
    ) external onlyRole(MINTER_ROLE) {
        require(ids.length == amounts.length, "IDs and amounts must have the same length");
        require(ids.length > 0, "Empty batch cannot be minted");
        require(to != address(0), "Minting to zero address is forbidden");

        _mintBatch(to, ids, amounts, "");
    }
    
    /**
     * @notice Burns multiple resource tokens in a single transaction
     * @dev Restricted to accounts holding BURNER_ROLE (CraftingSearch)
     * @param from Address whose resources will be destroyed
     * @param ids Resource identifiers to be burned
     * @param amounts Quantities for each resource
     */
    function burnBatch(
        address from,
        uint256[] calldata ids,
        uint256[] calldata amounts
    ) external onlyRole(BURNER_ROLE) {
        require(ids.length == amounts.length, "IDs and amounts must have the same length");
        require(ids.length > 0, "Empty batch cannot be burned");
        require(from != address(0), "Burn from zero address is forbidden");
        
        _burnBatch(from, ids, amounts);
    }
    
    /**
     * @notice Verifies interface compatibility
     * @param interfaceId The interface identifier to verify
     * @return bool indicating whether the interface is supported
     */
    function supportsInterface(
        bytes4 interfaceId
    ) public view override(ERC1155, AccessControl) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}
