// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC1155} from "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @notice ERC1155 token used to represent in-game resources (wood, iron, etc.).
 *         Minting and burning are role-gated so only `CraftingSearch` can mint
 *         resources on search and burn them on craft.
 */
contract ResourceNFT1155 is ERC1155, AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE"); // assign to CraftingSearch
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE"); // assign to CraftingSearch

    /**
     * @notice Example of resourse definition.
     *
     */
    uint256 public constant WOOD = 1;

    constructor(address admin) ERC1155("") {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    /**
     * @notice Mint a batch of resource tokens to `to`.
     * @param to Recipient of the minted resources.
     * @param ids Array of resource ids to mint.
     * @param amounts Corresponding amounts to mint for each id.
     * @dev Callable only by accounts with `MINTER_ROLE`.
     */
    function mintBatch(
        address to,
        uint256[] calldata ids,
        uint256[] calldata amounts
    ) external onlyRole(MINTER_ROLE) {
        _mintBatch(to, ids, amounts, "");
    }

    /**
     * @notice Burn a batch of resource tokens from `from`.
     * @param from Account to burn resources from.
     * @param ids Array of resource ids to burn.
     * @param amounts Corresponding amounts to burn for each id.
     * @dev Callable only by accounts with `BURNER_ROLE`.
     */
    function burnBatch(
        address from,
        uint256[] calldata ids,
        uint256[] calldata amounts
    ) external onlyRole(BURNER_ROLE) {
        _burnBatch(from, ids, amounts);
    }

    /// @inheritdoc ERC1155
    function supportsInterface(
        bytes4 interfaceId
    ) public view override(ERC1155, AccessControl) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}
