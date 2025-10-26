# ⚔️ Whitechain “Cossack Business” — Foundry Template

**Solidity 0.8.24** · **Foundry (forge)** · Minimal template (no metadata)  
**Target:** Whitechain Testnet (deploy + later verify)

This repo is a starter you can extend to complete the **WhiteBIT/NaUKMA assignment**.  
It compiles, deploys, and includes a passing smoke test. You will implement the game logic incrementally.

## 🔰 Assignment Summary

### 🪵 Resources (ERC1155)

- 6 base NFTs: **Wood**, **Iron**, **Gold**, **Leather**, **Stone**, **Diamond**

### 🛡️ Items (ERC721) — Craftable from Resources

| Item               | Recipe                      | Optional |
| ------------------ | --------------------------- | -------- |
| Cossack Sabre      | 3×Iron + 1×Wood + 1×Leather | No       |
| Elder Staff        | 2×Wood + 1×Gold + 1×Diamond | No       |
| Charakternyk Armor | 4×Leather + 2×Iron + 1×Gold | Yes      |
| Battle Bracelet    | 4×Iron + 2×Gold + 2×Diamond | Yes      |

## 🔄 Creation & Destruction Rules

- NFTs (ERC1155 & ERC721) **must not** be minted/burned directly — only via **Crafting/Search** and **Marketplace**
- ERC721 items are **burned only** on **Marketplace purchase**
- **MagicToken (ERC20)** is minted **only** by Marketplace on successful sale

## 🧪 Game Mechanics

### 🔍 Search

- Player can **search** every **60 seconds**
- Receives **3 random resources** (ERC1155)

### 🧰 Craft

- Consumes resources (burns ERC1155)
- Mints item (ERC721 with unique ID)

### 🛒 Marketplace

- Sell items (ERC721) for MagicToken
- On purchase:
  - Item is **burned**
  - Seller receives freshly **minted MagicToken**

## 📦 Deliverables

- Solidity **0.8.24**, deployed & verified on **Whitechain Testnet**
- 100% test coverage
- Deployment via **Foundry** (or Hardhat)
- NatSpec comments
- README with deployed addresses and run instructions
- Submit PR link to **Distedu**

## 🗂 Project Structure

```
.
├── foundry.toml
├── .env.example
├── remappings.txt
├── src/
│   ├── ResourceNFT1155.sol       # ERC1155 resources (roles only)
│   ├── ItemNFT721.sol            # ERC721 items (role-gated mint, add BURNER_ROLE)
│   ├── MagicToken.sol            # ERC20 MAGIC (Marketplace-only mint)
│   ├── CraftingSearch.sol        # implement search() & craft()
│   └── Marketplace.sol           # implement listing/purchase()
├── script/
│   └── Deploy.s.sol              # minimal deploy + role wiring
└── test/
    └── Template.t.sol            # smoke test (passing)
```

---

## 🧩 Implementation Guide

### `CraftingSearch.sol`

- `search()`:
  - Enforce 60s cooldown per `msg.sender`
  - Select 3 random resource IDs `[1..6]`
  - Call `ResourceNFT1155.mintBatch(msg.sender, ids, amounts)`
- `craft(itemType)`:
  - Store recipes (`mapping itemType => (resourceIds, amounts)`)
  - Burn resources via `ResourceNFT1155.burnBatch(...)`
  - Mint item via `ItemNFT721.mintTo(...)`

### `Marketplace.sol`

- Store listings: `tokenId => (seller, price)`
- `list(tokenId, price)`:
  - Require `msg.sender` is owner
  - Require `price > 0`
- `delist(tokenId)`:
  - Only seller can delist
- `purchase(tokenId)`:
  - Validate listing & ownership
  - Burn item
  - Mint `MAGIC` to seller

**Burn Pattern Options:**

1. Add `burn(uint256)` in `ItemNFT721` (role-gated) and grant Marketplace the role
2. Transfer to Marketplace, then burn as owner

> Template hints at **Option #1**

### `ItemNFT721.sol`

Add burn role:

```solidity
bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");

function burn(uint256 tokenId) external onlyRole(BURNER_ROLE) {
    _burn(tokenId);
}
```

Grant `BURNER_ROLE` to Marketplace in deploy script.

### `ResourceNFT1155.sol`

- Uses `MINTER_ROLE` and `BURNER_ROLE`
- Only `CraftingSearch` can mint/burn

### `MagicToken.sol`

- `MARKET_ROLE` exists
- Only `Marketplace` can mint on successful purchase

## ⚙️ Setup Instructions

https://getfoundry.sh/introduction/installation/

```bash
# Install Foundry
curl -L https://foundry.paradigm.xyz | bash
foundryup

# Clone repo
git clone https://github.com/pyaremenko/whitechain-hw-template.git crypto-hw
cd crypto-hw

# Install dependencies
forge install OpenZeppelin/openzeppelin-contracts@v5.0.2


# Environment
cp .env.example .env
```

`.env.example`

```ini
WHITECHAIN_RPC_URL=https://rpc-testnet.whitechain.io
PRIVATE_KEY=0xaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
```

## 🛠 Build & Test

```bash
forge clean
forge build -vv
forge test -vv
```

## 🚀 Deploy to Whitechain Testnet

```bash
# Dry run
forge script script/Deploy.s.sol:Deploy \
  --rpc-url https://rpc-testnet.whitechain.io \
  --private-key 0xaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa \
  --legacy

# Broadcast
forge script script/Deploy.s.sol:Deploy \
  --rpc-url https://rpc-testnet.whitechain.io \
  --private-key 0xaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa \
  --broadcast -vvv \
  --legacy
```

## Broadcast Result:
```
[⠊] Compiling...
No files changed, compilation skipped
Script ran successfully.

== Logs ==
  ResourceNFT1155: 0x5FBe71a9daDcaa8a41640b89dd7bEaC0e3CD2919
  ItemNFT721     : 0x1d4E665cDf69027413DbCB8E85E47B7cA7f58DD0
  MagicToken     : 0x37dBb8839a43a99aba72b45659e850B7986bEe89
  CraftingSearch : 0xf684C5C170e09534C42285E34270621EF7eCA582
  Marketplace    : 0x3d990e6c426c0254dbAAb9287Ed6d825a95f9C53
  Admin          : 0x8fd379246834eac74B8419FfdA202CF8051F7A03

## Setting up 1 EVM.

==========================

Chain 2625

Estimated gas price: 51.59780352 gwei

Estimated total gas used for script: 6695199

Estimated amount required: 0.34545756252930048 ETH

==========================

##### 2625
✅  [Success] Hash: 0x1921b53cdabf8f33aae582316da4b2403706ee62b4c9b1d4776e3e21637496a6
Contract Address: 0x37dBb8839a43a99aba72b45659e850B7986bEe89
Block: 40618039
Paid: 0.03858478587445248 ETH (747799 gas * 51.59780352 gwei)


##### 2625
✅  [Success] Hash: 0x41740c11f6702b74f68c7f92ccde4cfc6a97ea9b1098214651059ccad4f84cd2
Contract Address: 0x5FBe71a9daDcaa8a41640b89dd7bEaC0e3CD2919
Block: 40618039
Paid: 0.06902867670073344 ETH (1337822 gas * 51.59780352 gwei)


##### 2625
✅  [Success] Hash: 0xf94752b8edd6403007501c1b54f0a9c02e31c7b62381fa1160289e75bdf209a2
Contract Address: 0x1d4E665cDf69027413DbCB8E85E47B7cA7f58DD0
Block: 40618039
Paid: 0.06404262615318528 ETH (1241189 gas * 51.59780352 gwei)


##### 2625
✅  [Success] Hash: 0xddd530d7d7f378df046e910c0f218080a38e1e0a1ad6d70508ca737b8a8b7ca4
Contract Address: 0x3d990e6c426c0254dbAAb9287Ed6d825a95f9C53
Block: 40618039
Paid: 0.03692008593948672 ETH (715536 gas * 51.59780352 gwei)


##### 2625
✅  [Success] Hash: 0xa4b35b7fbad23b951a277c9071a0b6bc7f1424bda574d5d0fac8f2bd11c37e10
Block: 40618039
Paid: 0.00249170952978432 ETH (48291 gas * 51.59780352 gwei)


##### 2625
✅  [Success] Hash: 0x4b0e7ec2ebf0b684ab08d3541e4076f5464f7be5204e7e715a074acde3e044bb
Block: 40618039
Paid: 0.00249222550781952 ETH (48301 gas * 51.59780352 gwei)


##### 2625
✅  [Success] Hash: 0x849e17cc9a784919ee9fcc24f919f0f935f24c66fd21b1ae398fe61fc9097aa5
Contract Address: 0xf684C5C170e09534C42285E34270621EF7eCA582
Block: 40618039
Paid: 0.0444623432712192 ETH (861710 gas * 51.59780352 gwei)


##### 2625
✅  [Success] Hash: 0x15fdb29929ac095d4e940aeee65a37e0ddfb1082f13f350298f3433cdce5d1b9
Block: 40618039
Paid: 0.00249284468146176 ETH (48313 gas * 51.59780352 gwei)


##### 2625
✅  [Success] Hash: 0x94587afd016d874faa3cbc9b5a0340e76e25250b74b4ffa4a95f6f92278eac05
Block: 40618039
Paid: 0.00249284468146176 ETH (48313 gas * 51.59780352 gwei)

✅ Sequence #1 on 2625 | Total Paid: 0.26300814233960448 ETH (5097274 gas * avg 51.59780352 gwei)
                                                                                                    

==========================

ONCHAIN EXECUTION COMPLETE & SUCCESSFUL.

Transactions saved to: /Users/mazurok/edu/defi/whitechain-hw-template/broadcast/Deploy.s.sol/2625/run-latest.json

Sensitive values saved to: /Users/mazurok/edu/defi/whitechain-hw-template/cache/Deploy.s.sol/2625/run-latest.json
```
