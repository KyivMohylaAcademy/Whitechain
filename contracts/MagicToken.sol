// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title MagicToken
 * @notice Ігровий ERC20 токен. Мінт дозволено тільки Marketplace (MINTER_ROLE).
 * @dev Прямий мінт кінцевими користувачами заборонено.
 */
contract MagicToken is ERC20, AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("MAGIC_MINTER_ROLE"); // Marketplace

    constructor(address admin) ERC20("Magic Token", "MAGIC") {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    /// @notice Мінт токенів гравцю. Викликається лише Marketplace.
    function mint(address to, uint256 amount) external onlyRole(MINTER_ROLE) {
        _mint(to, amount);
    }
}
