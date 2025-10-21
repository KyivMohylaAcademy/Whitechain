
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC1155} from "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import {ERC1155Supply} from "@openzeppelin/contracts/token/ERC1155/extensions/ERC1155Supply.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title ResourceNFT1155
 * @notice ERC1155 contract for base game resources (wood, iron, gold, leather, stone, diamond).
 * @dev 
 * - Only authorized roles (CraftingSearch contract) can mint or burn tokens.
 * - Direct mint/burn by users is restricted.
 * - Extends ERC1155Supply to track per-token supply.
 */
contract ResourceNFT1155 is ERC1155, ERC1155Supply, AccessControl {

    /// @notice Role allowing minting of resources (assigned to CraftingSearch).
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE"); 

    /// @notice Role allowing burning of resources (assigned to CraftingSearch).
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");

    // --- Resource Type Constants ---
    uint256 public constant WOOD = 1;
    uint256 public constant IRON = 2;
    uint256 public constant GOLD = 3;
    uint256 public constant LEATHER = 4;
    uint256 public constant STONE = 5;
    uint256 public constant DIAMOND = 6;

    /**
     * @notice Initializes the contract and assigns admin privileges.
     * @param admin The address that receives DEFAULT_ADMIN_ROLE.
    */
    constructor(address admin) ERC1155("") {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    /**
     * @notice Mints a batch of resources to a player's address.
     * @dev Only callable by an address with MINTER_ROLE (CraftingSearch).
     * @param to The recipient address.
     * @param ids Array of resource IDs to mint.
     * @param amounts Corresponding quantities for each resource.
     */
    function mintBatch(address to, uint256[] calldata ids, uint256[] calldata amounts)
        external
        onlyRole(MINTER_ROLE)
    {
        _mintBatch(to, ids, amounts, "");
    }

    /**
     * @notice Burns a batch of resources from a player's address.
     * @dev Only callable by an address with BURNER_ROLE (CraftingSearch).
     * @param from The player address to burn resources from.
     * @param ids Array of resource IDs to burn.
     * @param amounts Corresponding quantities to burn.
     */
    function burnBatch(address from, uint256[] calldata ids, uint256[] calldata amounts)
        external
        onlyRole(BURNER_ROLE)
    {
        _burnBatch(from, ids, amounts);
    }

    /**
     * @dev Internal function override to support ERC1155Supply extension.
    */
    function _update(address from, address to, uint256[] memory ids, uint256[] memory values)
        internal
        override(ERC1155, ERC1155Supply)
    {
        super._update(from, to, ids, values);
    }

    /**
     * @inheritdoc ERC1155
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
