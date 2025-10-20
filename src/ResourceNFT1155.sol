// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC1155} from "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

pragma solidity ^0.8.24;

/**
 * @title ResourceNFT1155
 * @notice An ERC1155 contract for managing fungible resources with role-based minting and burning.
 * @dev Supports batch minting and burning of resources (e.g., Wood, Iron, Gold) by addresses with
 *      MINTER_ROLE and BURNER_ROLE, respectively. Integrates with AccessControl for role management.
 */
contract ResourceNFT1155 is ERC1155, AccessControl {
    /// @notice Role for minting resources (granted to CraftingSearch)
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");

    /// @notice Role for burning resources (granted to CraftingSearch)
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");

    /// @notice Resource ID for Wood
    uint256 public constant WOOD = 1;

    /// @notice Resource ID for Iron
    uint256 public constant IRON = 2;

    /// @notice Resource ID for Gold
    uint256 public constant GOLD = 3;

    /// @notice Resource ID for Leather
    uint256 public constant LEATHER = 4;

    /// @notice Resource ID for Stone
    uint256 public constant STONE = 5;

    /// @notice Resource ID for Diamond
    uint256 public constant DIAMOND = 6;


    /**
     * @notice Initializes the ResourceNFT1155 contract
     * @param admin Address that will have DEFAULT_ADMIN_ROLE
     */
    constructor(address admin) ERC1155("") {
        require(admin != address(0), "Admin address cannot be zero");
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    /**
     * @notice Mints a batch of resources to a specified address
     * @dev Only callable by addresses with MINTER_ROLE (CraftingSearch contract)
     * @param to Recipient address
     * @param ids Array of resource IDs to mint
     * @param amounts Array of amounts to mint for each resource
     */
    function mintBatch(
        address to,
        uint256[] calldata ids,
        uint256[] calldata amounts
    ) external onlyRole(MINTER_ROLE) {
        require(to != address(0), "Cannot mint to zero address");
        require(
            ids.length == amounts.length,
            "IDs and amounts length mismatch"
        );
        require(ids.length > 0, "Cannot mint empty batch");

        _mintBatch(to, ids, amounts, "");

    }

    /**
     * @notice Burns a batch of resources from a specified address
     * @dev Only callable by addresses with BURNER_ROLE (CraftingSearch contract)
     * @param from Address from which resources will be burned
     * @param ids Array of resource IDs to burn
     * @param amounts Array of amounts to burn for each resource
     */
    function burnBatch(
        address from,
        uint256[] calldata ids,
        uint256[] calldata amounts
    ) external onlyRole(BURNER_ROLE) {
        require(from != address(0), "Cannot burn from zero address");
        require(
            ids.length == amounts.length,
            "IDs and amounts length mismatch"
        );
        require(ids.length > 0, "Cannot burn empty batch");

        _burnBatch(from, ids, amounts);

    }

    /**
     * @notice Checks if contract supports a specific interface
     * @param interfaceId Interface ID to check
     * @return True if interface is supported
     */
    function supportsInterface(
        bytes4 interfaceId
    ) public view override(ERC1155, AccessControl) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}
