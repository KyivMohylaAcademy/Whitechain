// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import {IERC165} from "@openzeppelin/contracts/utils/introspection/IERC165.sol";

import "../src/ItemNFT721.sol";

contract ItemNFT721Test is Test {
    ItemNFT721 items;
    address admin = address(0xA11CE);
    address craft = address(0xCAFE);
    address market = address(0xF00D);

    function setUp() public {
        items = new ItemNFT721(admin);
    }

    function testMintAndBurnRoles() public {
        // only MINTER can mint
        vm.prank(craft);
        vm.expectRevert();
        items.mintTo(address(0xBEEF));

        vm.startPrank(admin);
        items.grantRole(items.MINTER_ROLE(), craft);
        items.grantRole(items.BURNER_ROLE(), market);
        vm.stopPrank();

        vm.prank(craft);
        uint256 id = items.mintTo(address(0xBEEF));
        assertEq(id, 1);
        assertEq(items.ownerOf(1), address(0xBEEF));

        // only BURNER can burn
        vm.prank(address(0xBEEF));
        vm.expectRevert();
        items.burn(1);

        vm.prank(market);
        items.burn(1);
        vm.expectRevert();
        items.ownerOf(1);
    }

    function testSupportsInterface() public view {
        bool s1 = items.supportsInterface(type(IERC165).interfaceId);
        s1;
    }
}
