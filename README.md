# Козацький бізнес (Cossack Business) 🎮⚔️

## Введення

Дане тестове завдання було підготовлено компанією WhiteBIT для студентів університету НаУКМА. Це завдання дає змогу компанії оцінити аналітичні, технічні та архітектурні навички кандидатів.

## Реалізація

### 📜 Контракти

1. **ResourceNFT1155** - Управління ресурсами (ERC1155)
2. **ItemNFT721** - Управління унікальними предметами (ERC721)
3. **MagicToken** - Ігрова валюта (ERC20)
4. **Crafting** - Пошук ресурсів та крафт предметів
5. **Marketplace** - Продаж предметів за токени

---

## Адреси контрактів (Whitechain Testnet)

```
{
  "ResourceNFT1155": "0x843FD8292fF904eC63934687AA6Ff4BCad139A44",
  "ItemNFT721": "0xCcE61cc1DeA267fDda29ca46FC9e805407FD4cD9",
  "MagicToken": "0x2b262De4D0d1ab7CA6DDfCe354d423edD4a9Be33",
  "Crafting": "0x4178983c4c082Db9E4BcB5ECD80a673e675baaCF",
  "Marketplace": "0xC6bB70ea10C1052fe6C364F6B43D70de0Cb70042"
}
```

## Інсталяція

### Передумови
- Node.js >= 18.0.0
- npm або yarn
- Гаманець з testnet токенами Whitechain

### Кроки встановлення

```bash

# 1. Встановити залежності
npm install

# 2. Створити .env файл
cp .env.example .env

# 3. .env
# PRIVATE_KEY=your_private_key_here
# WHITECHAIN_RPC_URL=https://rpc-testnet.whitechain.io
```

---

## Тестування

### Запуск тестів

```bash
npm run test

npm run test:coverage
```

### Результати покриття

```
----------------------------|---------|----------|---------|---------|
File                        | % Stmts | % Branch | % Funcs | % Lines |
----------------------------|---------|----------|---------|---------|
contracts/                  |     100 |     70.31|     100 |     100 |
  Crafting.sol              |     100 |      100 |     100 |     100 |
  ItemNFT721.sol            |     100 |     64.29|     100 |     100 |
  MagicToken.sol            |     100 |     66.67|     100 |     100 |
  Marketplace.sol           |     100 |       75 |     100 |     100 |
  ResourceNFT1155.sol       |     100 |     55.56|     100 |     100 |
----------------------------|---------|----------|---------|---------|
All files                   |     100 |     70.31|     100 |     100 |
----------------------------|---------|----------|---------|---------|
```

---

## Деплой

### Деплой у Whitechain Testnet

```bash
npm run compile

npm run deploy
```

Скрипт деплою автоматично:
1. Задеплоїть всі 5 контрактів
2. Налаштує ролі та дозволи
3. Збереже адреси у `deployments/whitechain-testnet.json`

---

## Верифікація

```bash
npm run verify
```

---

## Демонстрація крафту

### Автоматична демонстрація

```bash
# Запустити повну демонстрацію гри
npm run craft-demo
```