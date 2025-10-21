// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import {IERC165} from "@openzeppelin/contracts/utils/introspection/IERC165.sol";

import "../src/ResourceNFT1155.sol";
import "../src/CraftingSearch.sol";
import "../src/ItemNFT721.sol";

contract ResourceNFT1155Test is Test {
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

    function testMintAndBurnBatchByRoles() public {
        vm.prank(player);
        vm.expectRevert();
        res.mintBatch(player, _ids(), _amts());

        vm.startPrank(admin);
        uint256[] memory ids = _ids();
        uint256[] memory amts = _amts();
        res.grantRole(res.MINTER_ROLE(), admin);
        res.mintBatch(player, ids, amts);
        assertEq(res.balanceOf(player, 1), 1);
        assertEq(res.balanceOf(player, 2), 2);
        assertEq(res.balanceOf(player, 3), 3);

        vm.expectRevert();
        res.burnBatch(player, ids, amts);
        res.grantRole(res.BURNER_ROLE(), admin);
        res.burnBatch(player, ids, amts);
        assertEq(res.balanceOf(player, 1), 0);
        vm.stopPrank();
    }

    function testSupportsInterface() public view {
        bool s1 = res.supportsInterface(type(IERC165).interfaceId);
        s1;
    }

    function _ids() internal pure returns (uint256[] memory ids) {
        ids = new uint256[](3);
        ids[0] = 1;
        ids[1] = 2;
        ids[2] = 3;
    }

    function _amts() internal pure returns (uint256[] memory amts) {
        amts = new uint256[](3);
        amts[0] = 1;
        amts[1] = 2;
        amts[2] = 3;
    }
}
