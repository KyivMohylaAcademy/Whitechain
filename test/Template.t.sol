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
        items.grantRole(items.BURNER_ROLE(), address(mkt));
        magic.grantRole(magic.MARKET_ROLE(), address(mkt));
        vm.stopPrank();
        vm.prank(admin);
        cs.setRecipe(1, asArray(2,1,4), asArray(3,1,1));
    }

    function asArray(uint256 a, uint256 b, uint256 c) internal pure returns (uint256[] memory arr) {
        arr = new uint256[](3);
        arr[0] = a;
        arr[1] = b;
        arr[2] = c;
    }

    function test_deployed_and_roles_wired() public {
        assertTrue(address(res) != address(0));
        assertTrue(address(items) != address(0));
        assertTrue(address(magic) != address(0));
        assertTrue(address(cs) != address(0));
        assertTrue(address(mkt) != address(0));

        assertTrue(res.hasRole(res.MINTER_ROLE(), address(cs)));
        assertTrue(res.hasRole(res.BURNER_ROLE(), address(cs)));
        assertTrue(items.hasRole(items.MINTER_ROLE(), address(cs)));
        assertTrue(magic.hasRole(magic.MARKET_ROLE(), address(mkt)));
    }

    function test_search_and_craft_and_marketplace_flow() public {
        address player = address(0xB0B);
        vm.startPrank(player);

        cs.search();

        vm.expectRevert("CraftingSearch: cooldown");
        cs.search();

        vm.stopPrank();

        uint256[] memory ids = new uint256[](3);
        ids[0] = 2; ids[1] = 1; ids[2] = 4;
        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 3; amounts[1] = 1; amounts[2] = 1;

        vm.startPrank(admin);
        res.mintBatch(player, ids, amounts);
        vm.stopPrank();

        vm.startPrank(player);
        cs.craft(1);
        vm.stopPrank();

        assertEq(items.ownerOf(1), player);

        vm.startPrank(player);
        mkt.list(1, 100);
        vm.stopPrank();

        address buyer = address(0xCAFE);
        vm.startPrank(buyer);
        mkt.purchase(1);
        vm.stopPrank();

        vm.expectRevert();
        items.ownerOf(1);

        assertEq(magic.balanceOf(player), 100);
    }
}
