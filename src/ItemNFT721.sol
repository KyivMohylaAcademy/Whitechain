// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @notice Minimal ERC721 representing craftable items. Minting and burning
 *         are role-gated to allow controlled flows from `CraftingSearch` and
 *         `Marketplace` respectively.
 *
 * @dev Roles:
 * - MINTER_ROLE: allowed to mint new items (granted to `CraftingSearch`).
 * - BURNER_ROLE: allowed to burn items (granted to `Marketplace` when using
 *   the burn-on-purchase pattern).
 */
contract ItemNFT721 is ERC721, AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE"); // assign to CraftingSearch
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE"); // assign to Marketplace if using role-gated burn
    uint256 public nextId = 1;

    constructor(address admin) ERC721("Cossack Items", "CITEM") {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    /**
     * @notice Mint a new item to `to` and return its token id.
     * @param to Recipient of the newly minted item.
     * @return id The minted token id.
     * @dev Callable only by accounts with `MINTER_ROLE`.
     */
    function mintTo(
        address to
    ) external onlyRole(MINTER_ROLE) returns (uint256) {
        uint256 id = nextId++;
        _safeMint(to, id);
        return id;
    }

    /**
     * @notice Burn `tokenId`.
     * @param tokenId The id of the token to burn.
     * @dev Callable only by accounts with `BURNER_ROLE`.
     */
    /**
     * @notice Burn `tokenId`.
     * @param tokenId The id of the token to burn.
     * @dev Callable only by accounts with `BURNER_ROLE`.
     *      Marked `virtual` so test mocks can override burn behaviour.
     */
    function burn(uint256 tokenId) external virtual onlyRole(BURNER_ROLE) {
        _burn(tokenId);
    }
    function supportsInterface(
        bytes4 interfaceId
    ) public view override(ERC721, AccessControl) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}
