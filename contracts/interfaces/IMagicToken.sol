// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title IMagicToken
 * @notice Interface for the game's ERC20 currency token
 * @dev Tokens can only be minted through the Marketplace contract
 */
interface IMagicToken {
    /**
     * @notice Emitted when tokens are minted to a player
     * @param to Address receiving the tokens
     * @param amount Amount of tokens minted
     */
    event TokensMinted(address indexed to, uint256 amount);

    /**
     * @notice Mint tokens to a player
     * @dev Can only be called by the Marketplace contract
     * @param to Address to mint tokens to
     * @param amount Amount of tokens to mint
     */
    function mint(address to, uint256 amount) external;
}
