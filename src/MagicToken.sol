
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title MagicToken
 * @notice ERC20 token used as the in-game currency for the Cossack Business game.
 * @dev 
 * - Tokens can only be minted by the Marketplace contract (MARKET_ROLE).
 * - Direct minting by users is not permitted.
 */
contract MagicToken is ERC20, AccessControl {

    /// @notice Role that grants minting permission to the Marketplace contract.
    bytes32 public constant MARKET_ROLE = keccak256("MARKET_ROLE"); // Marketplace

    /**
     * @notice Initializes the token and sets admin privileges.
     * @param admin The address granted DEFAULT_ADMIN_ROLE.
     */
    constructor(address admin) ERC20("Magic Token", "MAGIC") {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    /**
     * @notice Mints MagicToken to a recipient address.
     * @dev Only callable by Marketplace contract (MARKET_ROLE).
     * @param to The address to receive newly minted tokens.
     * @param amount The number of tokens to mint.
    */
    function mint(address to, uint256 amount) external onlyRole(MARKET_ROLE) {
        _mint(to, amount);
    }
}
