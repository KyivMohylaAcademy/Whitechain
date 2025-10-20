**Solidity 0.8.24** · **Foundry (forge)** 
**Target:** Whitechain Testnet


## Contract addresses
```
  ResourceNFT1155: 0x3495a21f4e73a21ed172bE169555985De208d70B
  ItemNFT721     : 0x8a9a1820d45C844c663Cc3598eD8dFa158F12F69
  MagicToken     : 0xd5F62374c562FF85cBd9E179E04739479C8D2E05
  CraftingSearch : 0x50062e836792932F54a30007611970137b9885C6
  Marketplace    : 0xF1aDC6aEF09E31558EF33A45bfAFFfe49267E172
  Admin          : 0x7451502c1Fbe93cFd5615D610e59e673721C7Fe9
```

## Deploy to Whitechain Testnet

```bash
# Dry run
forge script script/Deploy.s.sol:Deploy \
  --rpc-url $WHITECHAIN_RPC_URL \
  --private-key $PRIVATE_KEY

# Broadcast
forge script script/Deploy.s.sol:Deploy \
  --rpc-url $WHITECHAIN_RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast -vvv
```

## Test Coverage
```
╭-------------------------+-----------------+-----------------+-----------------+----------------╮
| File                    | % Lines         | % Statements    | % Branches      | % Funcs        |
+================================================================================================+
| src/CraftingSearch.sol  | 100.00% (50/50) | 100.00% (56/56) | 100.00% (11/11) | 100.00% (3/3)  |
|-------------------------+-----------------+-----------------+-----------------+----------------|
| src/ItemNFT721.sol      | 100.00% (12/12) | 100.00% (9/9)   | 100.00% (0/0)   | 100.00% (4/4)  |
|-------------------------+-----------------+-----------------+-----------------+----------------|
| src/MagicToken.sol      | 100.00% (4/4)   | 100.00% (2/2)   | 100.00% (0/0)   | 100.00% (2/2)  |
|-------------------------+-----------------+-----------------+-----------------+----------------|
| src/Marketplace.sol     | 100.00% (18/18) | 100.00% (14/14) | 100.00% (12/12) | 100.00% (4/4)  |
|-------------------------+-----------------+-----------------+-----------------+----------------|
| src/ResourceNFT1155.sol | 100.00% (15/15) | 100.00% (12/12) | 100.00% (14/14) | 100.00% (4/4)  |
+================================================================================================+
```
### 🪵 Resources (ERC1155)

- 6 base NFTs: **Wood**, **Iron**, **Gold**, **Leather**, **Stone**, **Diamond**

### 🛡️ Items (ERC721) — Craftable from Resources

| Item               | Recipe                      |
| ------------------ | --------------------------- |
| Cossack Sabre      | 3×Iron + 1×Wood + 1×Leather |
| Elder Staff        | 2×Wood + 1×Gold + 1×Diamond |
| Charakternyk Armor | 4×Leather + 2×Iron + 1×Gold |
| Battle Bracelet    | 4×Iron + 2×Gold + 2×Diamond |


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
│   ├── ResourceNFT1155.sol       
│   ├── ItemNFT721.sol            
│   ├── MagicToken.sol            
│   ├── CraftingSearch.sol        
│   └── Marketplace.sol           
├── script/
│   └── Deploy.s.sol              
└── test/
    └── ContractsTests.t.sol            
```

---



