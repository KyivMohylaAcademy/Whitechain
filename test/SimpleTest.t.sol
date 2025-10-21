// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";

import {ResourceNFT1155} from "../src/ResourceNFT1155.sol";
import {ItemNFT721} from "../src/ItemNFT721.sol";
import {MagicToken} from "../src/MagicToken.sol";
import {CraftingSearch} from "../src/CraftingSearch.sol";
import {Marketplace} from "../src/Marketplace.sol";

contract SimpleTest is Test {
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
        items.grantRole(items.MINTER_ROLE(), address(cs));
        items.grantRole(items.BURNER_ROLE(), address(mkt));
        magic.grantRole(magic.MARKET_ROLE(), address(mkt));
        vm.stopPrank();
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
        assertTrue(items.hasRole(items.BURNER_ROLE(), address(mkt)));
        assertTrue(magic.hasRole(magic.MARKET_ROLE(), address(mkt)));
    }

    function test_search_cooldown() public {
        address player = address(0x1);
        
        // First search should work
        vm.prank(player);
        cs.search();
        
        // Second search immediately should fail
        vm.prank(player);
        vm.expectRevert("CraftingSearch: Search cooldown not expired");
        cs.search();
        
        // After cooldown, should work
        vm.warp(block.timestamp + 61);
        vm.prank(player);
        cs.search();
    }

    function test_search_generates_resources() public {
        address player = address(0x1);
        
        // Check initial state
        (bool canSearchNow, uint256 timeRemaining) = cs.canSearch(player);
        assertTrue(canSearchNow);
        assertEq(timeRemaining, 0);
        
        vm.prank(player);
        cs.search();
        
        // Check that player received 3 resources
        uint256 totalResources = 0;
        for (uint256 i = 1; i <= 6; i++) {
            totalResources += res.balanceOf(player, i);
        }
        assertEq(totalResources, 3);
    }

    function test_craft_cossack_sabre() public {
        address player = address(0x1);
        
        // Give player required resources manually
        vm.startPrank(address(cs));
        uint256[] memory resourceIds = new uint256[](3);
        uint256[] memory amounts = new uint256[](3);
        resourceIds[0] = 2; // IRON
        resourceIds[1] = 1; // WOOD
        resourceIds[2] = 4; // LEATHER
        amounts[0] = 3;
        amounts[1] = 1;
        amounts[2] = 1;
        res.mintBatch(player, resourceIds, amounts);
        vm.stopPrank();
        
        // Craft the item
        vm.prank(player);
        uint256 tokenId = cs.craft(1); // COSSACK_SABRE = 1
        
        // Check that item was minted
        assertEq(items.ownerOf(tokenId), player);
        assertEq(tokenId, 1);
        
        // Check that resources were burned
        assertEq(res.balanceOf(player, 2), 0); // IRON
        assertEq(res.balanceOf(player, 1), 0); // WOOD
        assertEq(res.balanceOf(player, 4), 0); // LEATHER
    }

    function test_marketplace_list_and_purchase() public {
        address seller = address(0x1);
        address buyer = address(0x2);
        uint256 price = 100;
        
        // Create an item for the seller
        vm.startPrank(address(cs));
        uint256[] memory resourceIds = new uint256[](3);
        uint256[] memory amounts = new uint256[](3);
        resourceIds[0] = 2; // IRON
        resourceIds[1] = 1; // WOOD
        resourceIds[2] = 4; // LEATHER
        amounts[0] = 3;
        amounts[1] = 1;
        amounts[2] = 1;
        res.mintBatch(seller, resourceIds, amounts);
        vm.stopPrank();
        
        vm.prank(seller);
        uint256 tokenId = cs.craft(1); // COSSACK_SABRE = 1
        
        // Approve marketplace to transfer the item
        vm.prank(seller);
        items.approve(address(mkt), tokenId);
        
        // List the item
        vm.prank(seller);
        mkt.list(tokenId, price);
        
        // Check listing
        (address listingSeller, uint256 listingPrice, bool active) = mkt.getListing(tokenId);
        assertEq(listingSeller, seller);
        assertEq(listingPrice, price);
        assertTrue(active);
        
        // Purchase the item
        vm.prank(buyer);
        mkt.purchase(tokenId);
        
        // Check that listing is inactive
        (, , active) = mkt.getListing(tokenId);
        assertFalse(active);
        
        // Check that item is burned (no longer exists)
        vm.expectRevert();
        items.ownerOf(tokenId);
        
        // Check that seller received MagicToken
        assertEq(magic.balanceOf(seller), price);
    }

    function test_can_search_function() public {
        // Deploy fresh contracts for this test
        ResourceNFT1155 freshRes = new ResourceNFT1155(admin);
        ItemNFT721 freshItems = new ItemNFT721(admin);
        CraftingSearch freshCs = new CraftingSearch(admin, freshRes, freshItems);
        
        // Grant roles
        vm.startPrank(admin);
        freshRes.grantRole(freshRes.MINTER_ROLE(), address(freshCs));
        freshRes.grantRole(freshRes.BURNER_ROLE(), address(freshCs));
        freshItems.grantRole(freshItems.MINTER_ROLE(), address(freshCs));
        vm.stopPrank();
        
        address player = address(0x1);
        
        // Initially can search
        (bool canSearchNow, uint256 timeRemaining) = freshCs.canSearch(player);
        assertTrue(canSearchNow);
        assertEq(timeRemaining, 0);
        
        // Debug: check if player has searched before
        uint256 lastSearchTime = freshCs.lastSearchTime(player);
        assertEq(lastSearchTime, 0);
        
        // After search, cannot search
        vm.prank(player);
        freshCs.search();
        
        (canSearchNow, timeRemaining) = freshCs.canSearch(player);
        assertFalse(canSearchNow);
        assertTrue(timeRemaining > 0);
        assertTrue(timeRemaining <= 60);
        
        // After cooldown, can search again
        vm.warp(block.timestamp + 61);
        (canSearchNow, timeRemaining) = freshCs.canSearch(player);
        assertTrue(canSearchNow);
        assertEq(timeRemaining, 0);
    }

    function test_get_recipe() public {
        (uint256[] memory resourceIds, uint256[] memory amounts) = cs.getRecipe(1); // COSSACK_SABRE = 1
        
        assertEq(resourceIds.length, 3);
        assertEq(amounts.length, 3);
        assertEq(resourceIds[0], 2); // IRON
        assertEq(amounts[0], 3);
        assertEq(resourceIds[1], 1); // WOOD
        assertEq(amounts[1], 1);
        assertEq(resourceIds[2], 4); // LEATHER
        assertEq(amounts[2], 1);
    }
}
