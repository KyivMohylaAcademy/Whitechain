# Cossack Business (DeFi Whitechain Project)

This project is a blockchain-based crafting and trading game using ERC1155, ERC721, and ERC20 smart contracts.

## Overview

In **Cossack Business**, players explore to collect resources (ERC1155), craft unique NFT items (ERC721), and sell them on a decentralized marketplace for **MagicToken (ERC20)**.

All logic — searching, crafting, and selling — is handled through dedicated smart contracts with restricted mint/burn access via roles.

## Smart Contract Architecture

| Contract | Type | Description |
|-----------|------|-------------|
| `ResourceNFT1155` | ERC1155 | Stores base resources: Wood, Iron, Gold, Leather, Stone, Diamond. Only `CraftingSearch` can mint/burn. |
| `ItemNFT721` | ERC721 | Stores crafted items (Sabre, Staff, Armor, Bracelet). Minted only by `CraftingSearch`; burned only by `Marketplace`. |
| `MagicToken` | ERC20 | In-game currency. Minted exclusively by the `Marketplace` contract after item sales. |
| `CraftingSearch` | Logic | Handles resource search (randomized every 60s) and item crafting recipes. |
| `Marketplace` | Logic | Allows players to list and sell crafted items for MagicToken. On purchase, item is burned and seller receives MagicToken. |


## Deployment Information

**Network:** Whitechain Testnet  
**Chain ID:** 2625  
**RPC URL:** `https://rpc-testnet.whitechain.io`  
**Compiler version:** `solc 0.8.24`  
**Framework:** Foundry

### Deployed Contracts

| Contract | Address |
|-----------|----------|
| `ResourceNFT1155` | [`0xa8bc38B2cf269348085BC190ddD967996a3B5ce0`](https://testnet.whitechain.io/address/0xa8bc38B2cf269348085BC190ddD967996a3B5ce0) |
| `ItemNFT721` | [`0x7104b26B433f29aE199719385370E594dC9cFa3E`](https://testnet.whitechain.io/address/0x7104b26B433f29aE199719385370E594dC9cFa3E) |
| `MagicToken` | [`0x82d0A3de06904Bb22c572Ef7224ad70Ced6E3E9c`](https://testnet.whitechain.io/address/0x82d0A3de06904Bb22c572Ef7224ad70Ced6E3E9c) |
| `CraftingSearch` | [`0x9F33763fF68117FBf361aa62D2cbA8B022987cBe`](https://testnet.whitechain.io/address/0x9F33763fF68117FBf361aa62D2cbA8B022987cBe) |
| `Marketplace` | [`0x5D392716146f9A5368692b7555B7560B3dBB5e35`](https://testnet.whitechain.io/address/0x5D392716146f9A5368692b7555B7560B3dBB5e35) |


## Test Coverage

```
╭-------------------------+-----------------+-----------------+----------------+-----------------╮
| File                    | % Lines         | % Statements    | % Branches     | % Funcs         |
+================================================================================================+
| src/CraftingSearch.sol  | 100.00% (36/36) | 100.00% (40/40) | 87.50% (7/8)   | 100.00% (4/4)   |
|-------------------------+-----------------+-----------------+----------------+-----------------|
| src/ItemNFT721.sol      | 100.00% (9/9)   | 100.00% (6/6)   | 100.00% (0/0)  | 100.00% (4/4)   |
|-------------------------+-----------------+-----------------+----------------+-----------------|
| src/MagicToken.sol      | 100.00% (4/4)   | 100.00% (2/2)   | 100.00% (0/0)  | 100.00% (2/2)   |
|-------------------------+-----------------+-----------------+----------------+-----------------|
| src/Marketplace.sol     | 100.00% (21/21) | 100.00% (17/17) | 83.33% (10/12) | 100.00% (4/4)   |
|-------------------------+-----------------+-----------------+----------------+-----------------|
| src/ResourceNFT1155.sol | 100.00% (10/10) | 100.00% (6/6)   | 100.00% (0/0)  | 100.00% (5/5)   |
|-------------------------+-----------------+-----------------+----------------+-----------------|
| Total                   | 100.00% (80/80) | 100.00% (71/71) | 85.00% (17/20) | 100.00% (19/19) |
╰-------------------------+-----------------+-----------------+----------------+-----------------╯
```

##  Deployment Instructions

### 1. Prerequisites
- Install [Foundry](https://book.getfoundry.sh/getting-started/installation)
- Have a funded Whitechain Testnet account with at least **0.7 WBT** for gas
- Create `.env` file (optional) with your private key and RPC URL:
```bash
PRIVATE_KEY=0xYOURKEY
RPC_URL=https://rpc-testnet.whitechain.io
```

### 2. Build
```bash
forge build
```

### 3. Test (100% coverage)
```bash
forge test -vv
```

### 4. Deploy to Whitechain Testnet
Use the provided deploy script and the `--legacy` flag (Whitechain RPC does not support EIP-1559):
```bash
forge script deploy/Deploy.s.sol:Deploy  \
 --rpc-url https://rpc-testnet.whitechain.io  \
 --private-key <YOUR_PRIVATE_KEY>  \
 --broadcast  --legacy --chain 2625
```

The deployment logs and contract addresses are automatically saved to:
```
broadcast/Deploy.s.sol/2625/run-latest.json
```

## Crafting Guide

Players interact with **CraftingSearch** to obtain resources and craft items.

### 1. Search for Resources
```solidity
craftingSearch.search()
```
- Can be called once every **60 seconds per player**
- Randomly grants 3 ERC1155 resource tokens

### 2. Craft Items
Use the following recipes (automatically mapped in contract):

| Item | Required Resources |
|------|--------------------|
| **Sabre** | 3× Iron, 1× Wood, 1× Leather |
| **Staff** | 2× Wood, 1× Gold, 1× Diamond |
| **Armor** | 4× Leather, 2× Iron, 1× Gold |
| **Bracelet** | 4× Iron, 2× Gold, 2× Diamond |

Call:
```solidity
craftingSearch.craft(itemType)
```
Where:
- `itemType = 0` → Sabre  
- `itemType = 1` → Staff  
- `itemType = 2` → Armor  
- `itemType = 3` → Bracelet

---

## Marketplace Usage

1. **List item for sale**
   ```solidity
   marketplace.list(tokenId, price)
   ```
   Price is denominated in **MagicToken**.

2. **Delist item**
   ```solidity
   marketplace.delist(tokenId)
   ```

3. **Purchase item**
   ```solidity
   marketplace.purchase(tokenId)
   ```
   - The item is burned on purchase  
   - Seller automatically receives freshly minted MagicToken  


