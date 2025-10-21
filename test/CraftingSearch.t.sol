// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";

import "../src/ResourceNFT1155.sol";
import "../src/ItemNFT721.sol";
import "../src/CraftingSearch.sol";

contract CraftingSearchTest is Test {
    ResourceNFT1155 res;
    ItemNFT721 items;
    CraftingSearch craft;
    address admin = address(0xA11CE);
    address player = address(0xBEEF);

    function setUp() public {
        vm.startPrank(admin);
        res = new ResourceNFT1155(admin);
        items = new ItemNFT721(admin);
        craft = new CraftingSearch(admin, res, items);
        res.grantRole(res.MINTER_ROLE(), address(craft));
        res.grantRole(res.BURNER_ROLE(), address(craft));
        items.grantRole(items.MINTER_ROLE(), address(craft));
        vm.stopPrank();
    }

    function testSearchCooldown() public {
        vm.startPrank(admin);
        craft = new CraftingSearch(admin, res, items);
        res.grantRole(res.MINTER_ROLE(), address(craft));
        res.grantRole(res.BURNER_ROLE(), address(craft));
        items.grantRole(items.MINTER_ROLE(), address(craft));
        vm.stopPrank();

        vm.startPrank(player);

        vm.warp(block.timestamp + 100);

        craft.search();

        vm.expectRevert(bytes("Cooldown has not expired"));
        craft.search();

        vm.warp(block.timestamp + 61);

        craft.search();

        vm.stopPrank();
    }

    function _mintRecipe(address to, uint256[] memory ids, uint256[] memory amts) internal {
        vm.startPrank(admin);
        res.grantRole(res.MINTER_ROLE(), admin);
        res.mintBatch(to, ids, amts);
        vm.stopPrank();
    }

    function testCraftAllItems() public {
        // SABRE: 3 IRON, 1 WOOD, 1 LEATHER
        uint256[] memory ids = new uint256[](3);
        uint256[] memory ams = new uint256[](3);
        ids[0] = 2;
        ids[1] = 1;
        ids[2] = 4;
        ams[0] = 3;
        ams[1] = 1;
        ams[2] = 1;
        _mintRecipe(player, ids, ams);
        vm.prank(player);
        uint256 sabre = craft.craft(0);
        assertEq(items.ownerOf(sabre), player);

        // STAFF: 2 WOOD, 1 GOLD, 1 DIAMOND
        ids[0] = 1;
        ids[1] = 3;
        ids[2] = 6;
        ams[0] = 2;
        ams[1] = 1;
        ams[2] = 1;
        _mintRecipe(player, ids, ams);
        vm.prank(player);
        craft.craft(1);

        // ARMOR: 4 LEATHER, 2 IRON, 1 GOLD
        ids[0] = 4;
        ids[1] = 2;
        ids[2] = 3;
        ams[0] = 4;
        ams[1] = 2;
        ams[2] = 1;
        _mintRecipe(player, ids, ams);
        vm.prank(player);
        craft.craft(2);

        // BRACELET: 4 IRON, 2 GOLD, 2 DIAMOND
        ids[0] = 2;
        ids[1] = 3;
        ids[2] = 6;
        ams[0] = 4;
        ams[1] = 2;
        ams[2] = 2;
        _mintRecipe(player, ids, ams);
        vm.prank(player);
        craft.craft(3);

        // invalid type
        vm.prank(player);
        vm.expectRevert(bytes("Invalid item type"));
        craft.craft(4);
    }

    function testCraftRevertsOnInsufficient() public {
        // give partial resources
        uint256[] memory ids = new uint256[](3);
        uint256[] memory ams = new uint256[](3);
        ids[0] = 2;
        ids[1] = 1;
        ids[2] = 4;
        ams[0] = 2;
        ams[1] = 1;
        ams[2] = 1;
        _mintRecipe(player, ids, ams);
        vm.prank(player);
        vm.expectRevert(bytes("Not enough resources"));
        craft.craft(0);
    }
}
