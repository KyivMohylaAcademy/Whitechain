// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";

import {ResourceNFT1155} from "../src/ResourceNFT1155.sol";
import {ItemNFT721} from "../src/ItemNFT721.sol";
import {MagicToken} from "../src/MagicToken.sol";
import {CraftingSearch} from "../src/CraftingSearch.sol";
import {Marketplace} from "../src/Marketplace.sol";

contract TemplateTest is Test {
    ResourceNFT1155 res;
    ItemNFT721 items;
    MagicToken magic;
    CraftingSearch cs;
    Marketplace mkt;

    address admin = address(0xA11CE);
    address public user = vm.addr(1);
    address public buyer = vm.addr(2);

    uint256 public constant ITEM_ID_SWORD = 1; // Рецепт ID 1 = Меч
    uint256 public constant RES_ID_WOOD = 1;   // Ресурс ID 1 = Дерево
    uint256 public constant RES_ID_ORE = 2;    // Ресурс ID 2 = Руда
    uint256 public constant LIST_PRICE = 100 ether; // 100 MAGIC
    
    function setUp() public {
        res = new ResourceNFT1155(admin);
        items = new ItemNFT721(admin);
        magic = new MagicToken(admin);
        cs = new CraftingSearch(admin, res, items);
        mkt = new Marketplace(admin, items, magic);

        // wire roles (mirrors Deploy.s.sol)
        vm.startPrank(admin);
        res.grantRole(res.MINTER_ROLE(), address(cs));
        res.grantRole(res.BURNER_ROLE(), address(cs));
        items.grantRole(items.MINTER_ROLE(), address(cs));
        magic.grantRole(magic.MARKET_ROLE(), address(mkt));
        res.grantRole(res.MINTER_ROLE(), address(this));
        items.grantRole(items.BURNER_ROLE(), address(mkt));
        vm.stopPrank();

        // --- Налаштування рецепту для тестів ---
        // Рецепт: 1 Меч (ID 1) = 5 Дерева (ID 1) + 2 Руди (ID 2)
        uint256[] memory resourceIds = new uint256[](2);
        resourceIds[0] = RES_ID_WOOD;
        resourceIds[1] = RES_ID_ORE;

        uint256[] memory amounts = new uint256[](2);
        amounts[0] = 5;
        amounts[1] = 2;

        vm.prank(admin);
        cs.addRecipe(ITEM_ID_SWORD, resourceIds, amounts);
    }

    function test_deployed_and_roles_wired() public {
        // contracts deployed
        assertTrue(address(res) != address(0));
        assertTrue(address(items) != address(0));
        assertTrue(address(magic) != address(0));
        assertTrue(address(cs) != address(0));
        assertTrue(address(mkt) != address(0));

        // core roles wired
        assertTrue(res.hasRole(res.MINTER_ROLE(), address(cs)));
        assertTrue(res.hasRole(res.BURNER_ROLE(), address(cs)));
        assertTrue(items.hasRole(items.MINTER_ROLE(), address(cs)));
        assertTrue(magic.hasRole(magic.MARKET_ROLE(), address(mkt)));
    }

    // --- Тести для CraftingSearch.search() ---

    /**
     * @notice Тест 1: Перевіряє, що перший виклик search() проходить успішно.
     */
    function test_search_succeeds_on_first_call() public {
        uint256 balance1_pre = res.balanceOf(user, 1);
        uint256 balance2_pre = res.balanceOf(user, 2);
        uint256 balance3_pre = res.balanceOf(user, 3);
        assertEq(balance1_pre + balance2_pre + balance3_pre, 0);

        vm.prank(user);
        cs.search();

        assertEq(cs.lastSearchTimestamp(user), block.timestamp);

        uint256 balance1_post = res.balanceOf(user, 1);
        uint256 balance2_post = res.balanceOf(user, 2);
        uint256 balance3_post = res.balanceOf(user, 3);
        assertEq(balance1_post + balance2_post + balance3_post, 3);
    }

    /**
     * @notice Тест 2: Перевіряє, що повторний виклик search() до закінчення кулдауну фейлиться.
     */
    function test_search_fails_on_cooldown() public {
        vm.prank(user);
        cs.search();

        vm.prank(user);
        vm.expectRevert("CraftingSearch: Cooldown not met");
        cs.search();
    }

    /**
     * @notice Тест 3: Перевіряє, що search() успішно працює знову після закінчення кулдауну.
     */
    function test_search_succeedsAfterCooldown() public {
        vm.prank(user);
        cs.search();

        uint256 balance_total_1 = res.balanceOf(user, 1) +
            res.balanceOf(user, 2) +
            res.balanceOf(user, 3);
        assertEq(balance_total_1, 3);

        uint256 cooldown = cs.SEARCH_COOLDOWN();
        vm.warp(block.timestamp + cooldown);

        vm.prank(user);
        cs.search();

        assertEq(cs.lastSearchTimestamp(user), block.timestamp);

        uint256 balance_total_2 = res.balanceOf(user, 1) +
            res.balanceOf(user, 2) +
            res.balanceOf(user, 3);
        assertEq(balance_total_2, 6);
    }

    // --- ТЕСТИ для CraftingSearch.craft() ---
    function _mintResourcesToUserFor(address forUser, uint256 woodAmount, uint256 oreAmount) internal {
        uint256[] memory ids = new uint256[](2);
        ids[0] = RES_ID_WOOD;
        ids[1] = RES_ID_ORE;

        uint256[] memory amounts = new uint256[](2);
        amounts[0] = woodAmount;
        amounts[1] = oreAmount;
        
        res.mintBatch(forUser, ids, amounts);
    }

    /**
     * @notice Тест 1: Перевіряє, що крафт фейлиться, якщо рецепт не існує.
     */
    function test_craft_fails_recipe_does_not_exist() public {
        uint256 NON_EXISTENT_TOKEN_ID = 99;
        
        vm.prank(user);
        vm.expectRevert("CraftingSearch: Recipe does not exist");
        cs.craft(NON_EXISTENT_TOKEN_ID);
    }

    /**
     * @notice Тест 2: Перевіряє, що крафт фейлиться, якщо у користувача недостатньо ресурсів.
     */
    function test_craft_fails_insufficient_resources() public {
        _mintResourcesToUserFor(user, 4, 2);

        vm.prank(user);
        vm.expectRevert("CraftingSearch: Insufficient resources");
        cs.craft(ITEM_ID_SWORD);
    }

    /**
     * @notice Тест 3: Перевіряє успішний крафт предмету.
     */
    function test_craft_succeeds() public {
        _mintResourcesToUserFor(user, 5, 2);
        
        assertEq(res.balanceOf(user, RES_ID_WOOD), 5);
        assertEq(res.balanceOf(user, RES_ID_ORE), 2);
        assertEq(items.balanceOf(user), 0);

        vm.prank(user);
        cs.craft(ITEM_ID_SWORD);

        assertEq(res.balanceOf(user, RES_ID_WOOD), 0);
        assertEq(res.balanceOf(user, RES_ID_ORE), 0);
        
        assertEq(items.balanceOf(user), 1);
        assertEq(items.ownerOf(ITEM_ID_SWORD), user);
    }

    /**
     * @notice Тест 4: Перевіряє, що після успішного крафту, повторний крафт неможливий.
     */
    function test_craft_fails_after_crafting() public {
        _mintResourcesToUserFor(user, 5, 2);
        vm.prank(user);
        cs.craft(ITEM_ID_SWORD);

        assertEq(res.balanceOf(user, RES_ID_WOOD), 0);
        assertEq(res.balanceOf(user, RES_ID_ORE), 0);
        
        vm.prank(user);
        vm.expectRevert("CraftingSearch: Insufficient resources");
        cs.craft(ITEM_ID_SWORD);
    }

    // --- НОВІ ТЕСТИ для Marketplace.list() ---

    function _craftItemForUser(address forUser, uint256 itemId) internal {
        require(itemId == ITEM_ID_SWORD, "Helper: Unknown itemID");

        _mintResourcesToUserFor(forUser, 5, 2);
        
        vm.startPrank(forUser);
        cs.craft(itemId);
        vm.stopPrank();
        
        assertEq(items.ownerOf(itemId), forUser);
    }

    /**
     * @notice Тест 1: Успішний лістинг предмету
     */
    function test_list_succeeds() public {
        _craftItemForUser(user, ITEM_ID_SWORD);
        
        uint256 price = LIST_PRICE; 
        vm.prank(user);
        
        vm.expectEmit(true, true, true, false, address(mkt));
        emit Marketplace.ItemListed(ITEM_ID_SWORD, user, price);
        
        mkt.list(ITEM_ID_SWORD, price);
        
        (address seller, uint256 priceFromListing) = mkt.listings(ITEM_ID_SWORD);
        assertEq(seller, user);
        assertEq(priceFromListing, price);
    }

    /**
     * @notice Тест 2: Фейл, якщо користувач не є власником
     */
    function test_list_failsNotOwner() public {
        _craftItemForUser(admin, ITEM_ID_SWORD);

        vm.prank(user);
        vm.expectRevert("Marketplace: Not owner");
        mkt.list(ITEM_ID_SWORD, LIST_PRICE);
    }

    /**
     * @notice Тест 3: Фейл, якщо ціна = 0
     */
    function test_list_failsPriceIsZero() public {
        _craftItemForUser(user, ITEM_ID_SWORD);

        vm.prank(user);
        vm.expectRevert("Marketplace: Price must be > 0");
        mkt.list(ITEM_ID_SWORD, 0);
    }

    /**
     * @notice Тест 4: Фейл, якщо предмет вже виставлено
     */
    function test_list_failsAlreadyListed() public {
        _craftItemForUser(user, ITEM_ID_SWORD);

        vm.prank(user);
        mkt.list(ITEM_ID_SWORD, LIST_PRICE);
        
        vm.prank(user);
        vm.expectRevert("Marketplace: Already listed");
        mkt.list(ITEM_ID_SWORD, 200 ether);
    }

    // --- ТЕСТИ для Marketplace.delist() ---

    /**
     * @notice Тест 1: Успішне зняття з лістингу
     */
    function test_delist_succeeds() public {
        _craftItemForUser(user, ITEM_ID_SWORD);
        vm.prank(user);
        mkt.list(ITEM_ID_SWORD, LIST_PRICE);

        (address seller, uint256 price) = mkt.listings(ITEM_ID_SWORD);
        assertEq(seller, user);

        vm.prank(user);
        vm.expectEmit(true, false, false, false, address(mkt));
        emit Marketplace.ItemDelisted(ITEM_ID_SWORD);
        mkt.delist(ITEM_ID_SWORD);

        (seller, price) = mkt.listings(ITEM_ID_SWORD);
        assertEq(seller, address(0));
        assertEq(price, 0);
    }

    /**
     * @notice Тест 2: Фейл, якщо намагається зняти не-продавець
     */
    function test_delist_failsNotSeller() public {
        _craftItemForUser(user, ITEM_ID_SWORD);
        vm.prank(user);
        mkt.list(ITEM_ID_SWORD, LIST_PRICE);

        vm.prank(buyer);
        vm.expectRevert("Marketplace: Not seller");
        mkt.delist(ITEM_ID_SWORD);
    }

    /**
     * @notice Тест 3: Фейл, якщо предмет не виставлено
     */
    function test_delist_failsNotListed() public {
        _craftItemForUser(user, ITEM_ID_SWORD);

        vm.prank(user);
        vm.expectRevert("Marketplace: Not listed");
        mkt.delist(ITEM_ID_SWORD);
    }

    // --- ТЕСТИ для Marketplace.purchase() ---

    /**
     * @notice Тест 1: Успішна покупка
     */
    function test_purchase_succeeds() public {
        _craftItemForUser(user, ITEM_ID_SWORD);
        vm.prank(user);
        mkt.list(ITEM_ID_SWORD, LIST_PRICE);

        assertEq(items.ownerOf(ITEM_ID_SWORD), user);
        assertEq(magic.balanceOf(user), 0);

        vm.prank(buyer);
        vm.expectEmit(true, true, true, true, address(mkt));
        emit Marketplace.ItemPurchased(ITEM_ID_SWORD, user, buyer, LIST_PRICE);
        mkt.purchase(ITEM_ID_SWORD);

        assertEq(magic.balanceOf(user), LIST_PRICE);
        
        (address seller, uint256 price) = mkt.listings(ITEM_ID_SWORD);
        assertEq(seller, address(0));
        assertEq(price, 0);

        vm.expectRevert("ERC721NonexistentToken(1)");
        items.ownerOf(ITEM_ID_SWORD);
    }

    /**
     * @notice Тест 2: Фейл, якщо предмет не виставлено
     */
    function test_purchase_failsNotListed() public {
        // 1. Створюємо предмет, але не виставляємо
        _craftItemForUser(user, ITEM_ID_SWORD);

        // 2. 'buyer' намагається купити
        vm.prank(buyer);
        vm.expectRevert("Marketplace: Not listed");
        mkt.purchase(ITEM_ID_SWORD);
    }

    /**
     * @notice Тест 3: Фейл, якщо продавець більше не володіє предметом
     */
    function test_purchase_failsSellerNoLongerOwns() public {
        // 1. Створюємо та виставляємо предмет
        _craftItemForUser(user, ITEM_ID_SWORD);
        vm.prank(user);
        mkt.list(ITEM_ID_SWORD, LIST_PRICE);
        
        // 2. Продавець ('user') передає NFT комусь іншому ('buyer')
        //    ПІСЛЯ лістингу, але ДО покупки
        vm.prank(user);
        items.transferFrom(user, buyer, ITEM_ID_SWORD);

        // 3. 'buyer' (або будь-хто інший) намагається купити
        vm.prank(buyer);
        vm.expectRevert("Marketplace: Seller no longer owns item");
        mkt.purchase(ITEM_ID_SWORD);
    }
}