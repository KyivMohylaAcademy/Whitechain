// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title ItemStaff721
 * @notice ERC721 предмет "Посох старійшини".
 *         Мінт дозволено лише Crafting (MINTER_ROLE).
 *         Спалення дозволено лише Marketplace (BURNER_ROLE).
 */
contract ItemStaff721 is ERC721, AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("STAFF_MINTER_ROLE"); // Crafting
    bytes32 public constant BURNER_ROLE = keccak256("STAFF_BURNER_ROLE"); // Marketplace

    uint256 private _nextId = 1;

    constructor(address admin) ERC721("Elder Staff", "STAFF") {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    /// @notice Мінт предмета гравцю. Лише Crafting.
    function mintTo(address to) external onlyRole(MINTER_ROLE) returns (uint256 tokenId) {
        tokenId = _nextId++;
        _safeMint(to, tokenId);
    }

    /// @notice Спалити предмет (проводить Marketplace після продажу).
    function burn(uint256 tokenId) external onlyRole(BURNER_ROLE) {
        _burn(tokenId);
    }

    function supportsInterface(bytes4 interfaceId)
    public
    view
    override(ERC721, AccessControl)
    returns (bool)
{
    return super.supportsInterface(interfaceId);
}
}
