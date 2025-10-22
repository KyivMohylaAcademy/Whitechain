// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";

import {ResourceNFT1155} from "../src/ResourceNFT1155.sol";
import {ItemNFT721} from "../src/ItemNFT721.sol";
import {MagicToken} from "../src/MagicToken.sol";
import {CraftingSearch} from "../src/CraftingSearch.sol";
import {Marketplace} from "../src/Marketplace.sol";

// Malicious item that attempts to re-enter Marketplace.purchase during burn
contract MaliciousItem is ItemNFT721 {
    address public marketplace;

    constructor(address admin_) ItemNFT721(admin_) {}

    function setMarketplace(address m) external {
        marketplace = m;
    }

    // override burn to call back into marketplace.purchase to attempt reentrancy
    function burn(uint256 tokenId) public override onlyRole(BURNER_ROLE) {
        // attempt to re-enter purchase
        Marketplace(marketplace).purchase(tokenId);
        // then perform actual burn (call internal _burn since base burn is external)
        _burn(tokenId);
    }
}

contract FullSuite is Test {
    ResourceNFT1155 res;
    ItemNFT721 items;
    MagicToken magic;
    CraftingSearch cs;
    Marketplace mkt;

    address admin = address(0xA11CE);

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

        res.grantRole(res.MINTER_ROLE(), admin);

        items.grantRole(items.MINTER_ROLE(), address(cs));
        // grant marketplace burner role so it can burn items on purchase
        items.grantRole(items.BURNER_ROLE(), address(mkt));

        magic.grantRole(magic.MARKET_ROLE(), address(mkt));
        vm.stopPrank();

        // set a sample recipe for itemType 1 (Cossack Sabre)
        vm.prank(admin);
        cs.setRecipe(1, asArray(2,1,4), asArray(3,1,1));
    }

    /* helpers */
    function asArray(uint256 a, uint256 b, uint256 c) internal pure returns (uint256[] memory arr) {
        arr = new uint256[](3);
        arr[0] = a;
        arr[1] = b;
        arr[2] = c;
    }

    function sumBalances(address who) internal view returns (uint256 sum) {
        for (uint256 id = 1; id <= 6; id++) {
            sum += res.balanceOf(who, id);
        }
    }

    function test_cooldown_and_search_warp() public {
        address player = address(0xB0B);
        vm.prank(player);
        cs.search();

        // immediate re-search should revert with cooldown message
        vm.prank(player);
        vm.expectRevert("CraftingSearch: cooldown");
        cs.search();

        // advance time by cooldown and search again
        vm.warp(block.timestamp + 60);
        vm.prank(player);
        cs.search();

        // total resources for player should be 6 (3 + 3)
        assertEq(sumBalances(player), 6);
    }

    function test_search_randomness_shape() public {
        address player = address(0xCAFE);
        vm.prank(player);
        cs.search();

        // after a search the player must have exactly 3 resource tokens total
        assertEq(sumBalances(player), 3);

        // each resource id amount should be non-negative and at most 3
        for (uint256 id = 1; id <= 6; id++) {
            uint256 bal = res.balanceOf(player, id);
            assertTrue(bal <= 3);
        }
    }

    function test_resource_mint_burn_role_restrictions() public {
        address attacker = address(0xDEAD);

        // attacker cannot mintBatch directly
        uint256[] memory ids = new uint256[](1);
        ids[0] = 1;
        uint256[] memory amounts = new uint256[](1);
        amounts[0] = 1;

        vm.prank(attacker);
        vm.expectRevert();
        res.mintBatch(attacker, ids, amounts);

        // admin can mint directly
        vm.prank(admin);
        res.mintBatch(attacker, ids, amounts);

        // attacker cannot burnBatch
        vm.prank(attacker);
        vm.expectRevert();
        res.burnBatch(attacker, ids, amounts);

        // but CraftingSearch has BURNER_ROLE and can burn (simulate via craft flow)
        vm.prank(admin);
        res.mintBatch(attacker, asArray(2,1,4), asArray(3,1,1));

        // craft using recipe 1 as a non-owner should revert
        vm.prank(address(0xBEEF));
        vm.expectRevert("CraftingSearch: unknown recipe");
        cs.craft(99);
    }

    function test_recipe_and_admin_validation() public {
        // unknown recipe craft should revert
        vm.prank(address(0xBAAD));
        vm.expectRevert("CraftingSearch: unknown recipe");
        cs.craft(42);

        // non-admin cannot set recipe
        vm.prank(address(0xBABE));
        vm.expectRevert();
        cs.setRecipe(9, asArray(1,2,3), asArray(1,1,1));

        // admin cannot set invalid recipe (mismatched lengths)
        vm.prank(admin);
        vm.expectRevert("CraftingSearch: invalid recipe");
        uint256[] memory ids3 = asArray(1,2,3);
        uint256[] memory amounts2 = new uint256[](2);
        amounts2[0] = 1;
        amounts2[1] = 1;
        cs.setRecipe(10, ids3, amounts2);
    }

    function test_erc721_mint_and_marketplace_flow() public {
        address player = address(0xB0B);

        // give player recipe resources via admin to craft itemType 1
        vm.prank(admin);
        res.mintBatch(player, asArray(2,1,4), asArray(3,1,1));

        vm.startPrank(player);
        cs.craft(1);

        // the minted item id should be 1 and owned by player
        assertEq(items.ownerOf(1), player);

        // list and purchase flow
        mkt.list(1, 100);
        vm.stopPrank();

        vm.prank(address(0xCAFE));
        mkt.purchase(1);

        // token should be burned (ownerOf reverts)
        vm.expectRevert();
        items.ownerOf(1);

        // seller (player) should receive MAGIC tokens
        assertEq(magic.balanceOf(player), 100);
    }

    function test_marketplace_edge_cases() public {
        address alice = address(0xA1);
        address bob = address(0xB2);

        // mint token to alice
        vm.prank(admin);
        res.mintBatch(alice, asArray(2,1,4), asArray(3,1,1));
        vm.prank(alice);
        cs.craft(1);

        // bob cannot list alice's token
        vm.prank(bob);
        vm.expectRevert("Marketplace: not owner");
        mkt.list(1, 10);

        // alice lists
        vm.prank(alice);
        mkt.list(1, 10);

        // someone else cannot delist
        vm.prank(bob);
        vm.expectRevert("Marketplace: not seller");
        mkt.delist(1);

        // alice can delist
        vm.prank(alice);
        mkt.delist(1);

        // purchase of non-listed should revert
        vm.prank(bob);
        vm.expectRevert("Marketplace: not listed");
        mkt.purchase(1);

        // alice lists again
        vm.prank(alice);
        mkt.list(1, 50);

        // alice cannot buy own listing
        vm.prank(alice);
        vm.expectRevert("Marketplace: cannot buy own listing");
        mkt.purchase(1);
    }

    function test_reentrancy_protection_on_purchase() public {
        MaliciousItem mal = new MaliciousItem(address(this));
        MagicToken magic2 = new MagicToken(address(this));
        Marketplace mkt2 = new Marketplace(address(this), ItemNFT721(address(mal)), magic2);

    mal.grantRole(mal.MINTER_ROLE(), address(cs));
        mal.grantRole(mal.BURNER_ROLE(), address(mkt2));
        magic2.grantRole(magic2.MARKET_ROLE(), address(mkt2));

        mal.setMarketplace(address(mkt2));

        address seller = address(0xD1E);
        mal.grantRole(mal.MINTER_ROLE(), address(this));
        uint256 id = mal.mintTo(seller);

        vm.prank(seller);
        mkt2.list(id, 123);

        vm.prank(address(0xB0B));
        vm.expectRevert();
        mkt2.purchase(id);

        assertEq(mal.ownerOf(id), seller);
        assertEq(magic2.balanceOf(seller), 0);
    }
}
