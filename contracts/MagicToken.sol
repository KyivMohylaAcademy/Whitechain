// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "./interfaces/IMagicToken.sol";

/**
 * @title MagicToken
 * @notice ERC20 token used as in-game currency
 * @dev Can only be minted by the Marketplace contract when players sell items
 * Direct minting through this contract is forbidden
 */
contract MagicToken is ERC20, AccessControl, IMagicToken {
    /// @notice Role identifier for contracts that can mint tokens
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");

    /**
     * @notice Initializes the MagicToken contract
     * @dev Grants DEFAULT_ADMIN_ROLE to the deployer
     * No initial supply is minted
     */
    constructor() ERC20("Magic Token", "MAGIC") {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
    }

    /**
     * @notice Mint tokens to a player
     * @dev Can only be called by addresses with MINTER_ROLE (Marketplace)
     * @param to Address to mint tokens to
     * @param amount Amount of tokens to mint
     */
    function mint(address to, uint256 amount) external override onlyRole(MINTER_ROLE) {
        require(to != address(0), "MagicToken: mint to zero address");
        require(amount > 0, "MagicToken: amount must be greater than zero");
        
        _mint(to, amount);
        emit TokensMinted(to, amount);
    }

    /**
     * @notice Get the number of decimals used by the token
     * @return The number of decimals (18)
     */
    function decimals() public pure override returns (uint8) {
        return 18;
    }

    /**
     * @notice Check if contract supports an interface
     * @param interfaceId Interface identifier
     * @return True if interface is supported
     */
    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(AccessControl)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
