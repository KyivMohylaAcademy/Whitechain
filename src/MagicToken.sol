// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title MagicToken
 * @notice An ERC20 token contract with role-based minting and burning capabilities.
 * @dev Extends OpenZeppelin's ERC20, AccessControl, and Ownable. Only addresses with MARKET_ROLE
 *      (e.g., Marketplace contract) can mint tokens. Includes public burn and admin-only burnFrom functions.
 */
contract MagicToken is ERC20, AccessControl, Ownable {
    /// @notice Role for minting tokens (granted to Marketplace)
    bytes32 public constant MARKET_ROLE = keccak256("MARKET_ROLE");


    /**
     * @notice Initializes the MagicToken contract
     * @param admin Address that will have DEFAULT_ADMIN_ROLE
     */
    constructor(address admin) ERC20("Magic Token", "MAGIC") Ownable(admin) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    /**
     * @notice Mints new MAGIC tokens to a specified address
     * @dev Only callable by addresses with MARKET_ROLE (Marketplace contract).
     * Called when an item is successfully sold on the marketplace.
     * @param to Recipient address (seller of the item)
     * @param amount Amount of MAGIC tokens to mint
     */
    function mint(address to, uint256 amount) external onlyRole(MARKET_ROLE) {
        require(to != address(0), "Cannot mint to zero address");
        require(amount > 0, "Amount must be greater than zero");

        _mint(to, amount);

    }

    /**
     * @notice Allows token holders to burn their own tokens
     * @param amount Amount of tokens to burn
     */
    function burn(uint256 amount) external {
        require(amount > 0, "Amount must be greater than zero");
        require(balanceOf(msg.sender) >= amount, "Insufficient balance");

        _burn(msg.sender, amount);

    }

    /**
     * @notice Allows admin to burn tokens from any address
     * @dev Only callable by addresses with DEFAULT_ADMIN_ROLE
     * @param from Address from which to burn tokens
     * @param amount Amount of tokens to burn
     */
    function burnFrom(address from, uint256 amount) external onlyRole(DEFAULT_ADMIN_ROLE) {
        require(from != address(0), "Cannot burn from zero address");
        require(amount > 0, "Amount must be greater than zero");
        require(balanceOf(from) >= amount, "Insufficient balance");

        _burn(from, amount);

    }


    /**
     * @notice Checks if contract supports a specific interface
     * @param interfaceId Interface ID to check
     * @return True if interface is supported
     */
    function supportsInterface(
        bytes4 interfaceId
    ) public view override(AccessControl) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}
