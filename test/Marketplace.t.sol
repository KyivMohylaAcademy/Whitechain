// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";

import "../src/ItemNFT721.sol";
import "../src/MagicToken.sol";
import "../src/Marketplace.sol";

contract MarketplaceTest is Test {
    ItemNFT721 items;
    MagicToken magic;
    Marketplace market;
    address admin = address(0xA11CE);
    address seller = address(0xCAFE);
    address buyer = address(0xBEEF);

    function setUp() public {
        vm.startPrank(admin);
        items = new ItemNFT721(admin);
        magic = new MagicToken(admin);
        market = new Marketplace(admin, items, magic);
        items.grantRole(items.BURNER_ROLE(), address(market));
        magic.grantRole(magic.MARKET_ROLE(), address(market));
        vm.stopPrank();

        vm.startPrank(admin);
        items.grantRole(items.MINTER_ROLE(), admin);
        items.mintTo(seller);
        vm.stopPrank();
    }

    function testListDelistAndPurchase() public {
        vm.startPrank(seller);
        vm.expectRevert(bytes("Price=0"));
        market.list(1, 0);

        market.list(1, 1000);
        vm.stopPrank();

        
        vm.prank(seller);
        items.transferFrom(seller, seller, 1); 

        vm.prank(buyer);
        
        market.purchase(1);
        assertEq(magic.balanceOf(seller), 1000);

        
        vm.expectRevert(bytes("Not listed"));
        market.purchase(1);
    }

    function testDelistOnlySeller() public {
        vm.prank(seller);
        market.list(1, 42);

        vm.prank(buyer);
        vm.expectRevert(bytes("Not seller"));
        market.delist(1);

        vm.prank(seller);
        market.delist(1);

        vm.expectRevert(bytes("Not listed"));
        market.delist(1);
    }
}
