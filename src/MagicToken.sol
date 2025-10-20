// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
/**
 * @title MagicToken (Template)
 * @notice Minimal ERC20 with role-gated mint. No direct public mint.
 *
 * TODO :
 * - Restrict that only Marketplace can mint on successful sale.
 * - Enforce any sale accounting you need on Marketplace side.
 */
contract MagicToken is ERC20, AccessControl, Ownable {
    bytes32 public constant MARKET_ROLE = keccak256("MARKET_ROLE"); // assign to Marketplace

    /**
     * @notice Sets up the token contract with administrative privileges
     * @param admin Account that receives admin permissions (DEFAULT_ADMIN_ROLE)
     */
    constructor(address admin) ERC20("Magic Token", "MAGIC") Ownable(admin) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }
    
    /**
     * @notice Mints new Magic tokens for a recipient
     * @dev Restricted to MARKET_ROLE holders (Marketplace contract).
     * Triggered upon successful item sales in the marketplace.
     * @param to Destination address (item seller)
     * @param amount Quantity of Magic tokens to create
     */
    function mint(address to, uint256 amount) external onlyRole(MARKET_ROLE) {
        //require(to != address(0), "Minting to zero address is forbidden");
        //require(amount > 0, "Cannot mint 0 tockens");
        
        _mint(to, amount);
    }
}
