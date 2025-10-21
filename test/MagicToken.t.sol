// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../src/MagicToken.sol";

contract MagicTokenTest is Test {
    MagicToken magic;
    address admin = address(this); 
    address market = address(0xF00D);
    address user = address(0xBEEF);

    function setUp() public {
        magic = new MagicToken(admin);
    }

    function testOnlyMarketCanMint() public {
        vm.prank(market);
        vm.expectRevert();
        magic.mint(user, 1 ether);

        magic.grantRole(magic.MARKET_ROLE(), market);

        vm.prank(market);
        magic.mint(user, 123);
        assertEq(magic.balanceOf(user), 123);
    }
}
