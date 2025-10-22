// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @notice ERC20 token used as the marketplace currency. Minting is role-gated
 *         to the MARKET_ROLE so only the Marketplace contract can mint tokens
 *         when a sale completes.
 */
contract MagicToken is ERC20, AccessControl {
    bytes32 public constant MARKET_ROLE = keccak256("MARKET_ROLE");

    constructor(address admin) ERC20("Magic Token", "MAGIC") {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    /**
     * @notice Mint `amount` tokens to `to`.
     * @param to Recipient of minted tokens.
     * @param amount Amount of tokens to mint.
     * @dev Callable only by accounts with `MARKET_ROLE` (intended for Marketplace).
     */
    function mint(address to, uint256 amount) external onlyRole(MARKET_ROLE) {
        _mint(to, amount);
    }
}
