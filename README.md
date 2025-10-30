# Whitechain Testnet

Solidity **0.8.24** · Hardhat + TypeScript · ERC1155/721/20 · Пошук (кд 60с) → Крафт → Маркетплейс **спалює** предмет і **мінтить MAGIC** продавцю. У контрактах — NatSpec. Мета: 100% покриття тестами.

## Контракти

* `ResourceNFT1155` — 6 ресурсів (Wood, Iron, Gold, Leather, Stone, Diamond). Mint/Burn **лише за ролями**.
* `ItemNFT721` — предмети; **mint тільки Crafting**, **burn тільки Marketplace**.
* `MagicToken` — ERC20; **mint тільки Marketplace**.
* `Search` — раз на **60с** видає 3 випадкові ресурси.
* `Crafting` — спалює ресурси, мінтить предмети.
* `Marketplace` — лістинг/купівля; при купівлі: burn предмета, mint MAGIC продавцю.

## Швидкий старт

```bash
npm i
cp .env.example .env
npm run build
npm run deploy:testnet
```

Мережа (testnet): `https://rpc-testnet.whitechain.io`, chainId **2625**.

## Видача ролей

```bash
RES_ADDRESS=0x... ITEMS_ADDRESS=0x... SEARCH_ADDRESS=0x... CRAFT_ADDRESS=0x... \
  npx hardhat run scripts/01_seed_roles.ts --network whitechainTestnet
```

Надає: 1155.MINTER → Search; 1155.BURNER → Crafting; 721.MINTER → Crafting; всередині Marketplace: 721.MARKETPLACE + MAGIC.MINTER → Marketplace.

## Демо

1. `Search.search()` → зачекайте 60с за потреби.
2. `Crafting.craftSaber("ipfs://saber.json")`.
3. `Item721.approve(Marketplace, tokenId)`; `Marketplace.list(tokenId, price)`.
4. Покупець: `Marketplace.buy(listingId)` → предмет **спалено**, продавець отримує **MAGIC**.

## Адреси (деплой на Whitechain Testnet)

```
Resource1155: 0xb011F92835e96AE0B700c83d6a754c78533F8A00
Item721:      0x8cD5b000c8BD244D268dffe57D71904a5F8c6664
MagicToken:   0xBE3F7400D61C4e0b43988805957d6adDA3cf5b4A
Search:       0xbD89993072BbcC2cADec4bfd020131EB5001D4F1
Crafting:     0x0b316d6170D18ddbAa775c304B8081Ae2d1F94a1
Marketplace:  0x467df6CF50d6DCf2E2665b54e84e8a5671c1F7e8
```

## Покриття тестами (звіт)

| Файл                |   % Stmts |  % Branch |   % Funcs |   % Lines |
| ------------------- | --------: | --------: | --------: | --------: |
| Crafting.sol        |    100.00 |    100.00 |    100.00 |    100.00 |
| ItemSabre721.sol    |     75.00 |    100.00 |     75.00 |     80.00 |
| ItemStaff721.sol    |     75.00 |    100.00 |     75.00 |     80.00 |
| MagicToken.sol      |    100.00 |    100.00 |    100.00 |    100.00 |
| Marketplace.sol     |    100.00 |     83.33 |    100.00 |    100.00 |
| ResourceNFT1155.sol |     83.33 |     75.00 |     83.33 |     83.33 |
| Search.sol          |    100.00 |    100.00 |    100.00 |    100.00 |
| **Усього**          | **91.89** | **88.46** | **88.00** | **94.64** |

