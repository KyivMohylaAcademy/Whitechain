## Contract addresses
```
  ResourceNFT1155: 0x1064D646217129Dc98F1de28D3c1549Dc4FAD62a
  ItemNFT721     : 0x0784cFbf490F0Caa38679e00D360452573b698eF
  MagicToken     : 0xc48071652Fe1674765e32619085F13fA7b425A06
  CraftingSearch : 0x5D9bD2a3249A72AE9d0DFb0a2Fd9E59867c937B6
  Marketplace    : 0x903ce467074cd72E9b2d628C4528C56B1A547B3E
  Admin          : 0x7aEFa80A3f30CE231221C4B79f04996F80733CD3
```
**All contract are verified in whitechaing testnet**

## Test Coverage
Test coverage is 100% for all contracts
```
╭-------------------------+------------------+------------------+-----------------+----------------╮
| File                    | % Lines          | % Statements     | % Branches      | % Funcs        |
+==================================================================================================+
| src/CraftingSearch.sol  | 100.00% (70/70)  | 100.00% (82/82)  | 100.00% (12/12) | 100.00% (5/5)  |
|-------------------------+------------------+------------------+-----------------+----------------|
| src/ItemNFT721.sol      | 100.00% (13/13)  | 100.00% (11/11)  | 100.00% (4/4)   | 100.00% (4/4)  |
|-------------------------+------------------+------------------+-----------------+----------------|
| src/MagicToken.sol      | 100.00% (17/17)  | 100.00% (13/13)  | 100.00% (14/14) | 100.00% (5/5)  |
|-------------------------+------------------+------------------+-----------------+----------------|
| src/Marketplace.sol     | 100.00% (23/23)  | 100.00% (20/20)  | 100.00% (20/20) | 100.00% (4/4)  |
|-------------------------+------------------+------------------+-----------------+----------------|
| src/ResourceNFT1155.sol | 100.00% (15/15)  | 100.00% (12/12)  | 100.00% (14/14) | 100.00% (4/4)  |
╰-------------------------+------------------+------------------+-----------------+----------------╯
```

## Deploy to Whitechain Testnet

```bash
# Dry run
forge script script/Deploy.s.sol:Deploy \
  --rpc-url $WHITECHAIN_RPC_URL \
  --private-key $PRIVATE_KEY --legacy

# Broadcast
forge script script/Deploy.s.sol:Deploy \
  --rpc-url $WHITECHAIN_RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast -vvv --legacy
```
Note: env variables don't work in windows, so replace $WHITECHAIN_RPC_URL with rpc url and $PRIVATE_KEY with your private key in the command