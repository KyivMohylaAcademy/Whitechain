// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {IERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {IAccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

import {ResourceNFT1155} from "../src/ResourceNFT1155.sol";
import {ItemNFT721} from "../src/ItemNFT721.sol";
import {MagicToken} from "../src/MagicToken.sol";
import {CraftingSearch} from "../src/CraftingSearch.sol";
import {Marketplace} from "../src/Marketplace.sol";

contract ContractsTests is Test {
    ResourceNFT1155 resources;
    ItemNFT721 items;
    MagicToken magic;
    Marketplace marketplace;
    CraftingSearch crafting;

    address admin = address(this);
    address alice = vm.addr(1);
    address bob = vm.addr(2);
    address carol = vm.addr(3);

    function setUp() public {
        resources = new ResourceNFT1155(admin);
        items = new ItemNFT721(admin);
        magic = new MagicToken(admin);
        marketplace = new Marketplace(admin, items, magic);
        crafting = new CraftingSearch(admin, resources, items);

        resources.grantRole(resources.MINTER_ROLE(), address(crafting));
        resources.grantRole(resources.BURNER_ROLE(), address(crafting));
        resources.grantRole(resources.MINTER_ROLE(), address(admin));
        resources.grantRole(resources.BURNER_ROLE(), address(admin));

        items.grantRole(items.MINTER_ROLE(), address(crafting));
        items.grantRole(items.BURNER_ROLE(), address(marketplace));

        magic.grantRole(magic.MARKET_ROLE(), address(marketplace));
    }

    function test_deployed_and_roles_wired() public {
        // contracts deployed
        assertTrue(address(resources) != address(0));
        assertTrue(address(items) != address(0));
        assertTrue(address(magic) != address(0));
        assertTrue(address(crafting) != address(0));
        assertTrue(address(marketplace) != address(0));

        // core roles wired
        assertTrue(resources.hasRole(resources.MINTER_ROLE(), address(crafting)));
        assertTrue(resources.hasRole(resources.BURNER_ROLE(), address(crafting)));
        assertTrue(items.hasRole(items.MINTER_ROLE(), address(crafting)));
        assertTrue(magic.hasRole(magic.MARKET_ROLE(), address(marketplace)));
    }


    function test_search_success_and_cooldown() public {
        vm.startPrank(alice);
        vm.warp(block.timestamp + 61);
        crafting.search();
        vm.expectRevert("Search is on cooldown for you");
        crafting.search();
        vm.warp(block.timestamp + 61);
        crafting.search();
        vm.stopPrank();
    }


    function test_craft_fails_without_resources() public {
        vm.startPrank(alice);
        vm.expectRevert("Not enough resources to craft");
        crafting.craft(0);
        vm.stopPrank();
    }


    function test_craft_success_for_all_items() public {
        vm.startPrank(alice);
        uint256[] memory ids = new uint256[](6);
        uint256[] memory amts = new uint256[](6);
        for (uint256 i = 0; i < 6; i++) {
            ids[i] = i+1; 
            amts[i] = 10; 
        }
        vm.stopPrank();
        vm.startPrank(admin);
        resources.mintBatch(alice, ids, amts);
        vm.stopPrank();


        vm.startPrank(alice);
        for (uint256 i = 0; i < 4; i++) {
            crafting.craft(i);
        }
        vm.stopPrank();
    }

    /* ---------------- ResourceNFT1155 tests ---------------- */
    function test_craft_success_burns_resources_and_mints_item() public {
        uint256[] memory ids = new uint256[](3);
        uint256[] memory amounts = new uint256[](3);
        ids[0] = 2; 
        ids[1] = 1; 
        ids[2] = 4; 
        amounts[0] = 3; 
        amounts[1] = 1; 
        amounts[2] = 1;

        resources.mintBatch(alice, ids, amounts);

        vm.prank(alice);
        crafting.craft(0);

        assertEq(items.ownerOf(1), alice);
        assertEq(uint256(items.tokenToCategory(1)), uint256(ItemNFT721.ItemType.SABRE_OF_COSSACK));

        assertEq(resources.balanceOf(alice, 2), 0);
        assertEq(resources.balanceOf(alice, 1), 0); 
        assertEq(resources.balanceOf(alice, 4), 0); 
    }


    function test_constructor_reverts_zero_address() public {
        vm.expectRevert("Admin address must not be zero");
        new ResourceNFT1155(address(0));
    }


    function test_mintBatch_reverts_length_mismatch() public {
        uint256[] memory ids = new uint256[](2);
        uint256[] memory amounts = new uint256[](1);
        ids[0] = 1;
        ids[1] = 2;
        amounts[0] = 10;

        vm.prank(admin);
        vm.expectRevert("IDs and amounts must have the same length");
        resources.mintBatch(alice, ids, amounts);
    }

    function test_mintBatch_reverts_empty_batch() public {
        uint256[] memory ids = new uint256[](0);
        uint256[] memory amounts = new uint256[](0);

        vm.prank(admin);
        vm.expectRevert("Empty batch cannot be minted");
        resources.mintBatch(alice, ids, amounts);
    }

    function test_mintBatch_reverts_zero_address() public {
        uint256[] memory ids = new uint256[](1);
        uint256[] memory amounts = new uint256[](1);
        ids[0] = 1;
        amounts[0] = 10;

        vm.prank(admin);
        vm.expectRevert("Minting to zero address is forbidden");
        resources.mintBatch(address(0), ids, amounts);
    }

    function test_burnBatch_reverts_length_mismatch() public {
        uint256[] memory ids = new uint256[](2);
        uint256[] memory amounts = new uint256[](1);
        ids[0] = 1;
        ids[1] = 2;
        amounts[0] = 10;

        vm.prank(admin);
        vm.expectRevert("IDs and amounts must have the same length");
        resources.burnBatch(alice, ids, amounts);
    }

    function test_burnBatch_reverts_empty_batch() public {
        uint256[] memory ids = new uint256[](0);
        uint256[] memory amounts = new uint256[](0);

        vm.prank(admin);
        vm.expectRevert("Empty batch cannot be burned");
        resources.burnBatch(alice, ids, amounts);
    }

    function test_burnBatch_reverts_zero_address() public {
        uint256[] memory ids = new uint256[](1);
        uint256[] memory amounts = new uint256[](1);
        ids[0] = 1;
        amounts[0] = 10;

        vm.prank(admin);
        vm.expectRevert("Burn from zero address is forbidden");
        resources.burnBatch(address(0), ids, amounts);
    }

    function test_supportsInterface() public {
        // ERC1155 interface ID: 0xd9b67a26
        bool supportsERC1155 = resources.supportsInterface(0xd9b67a26);
        assertTrue(supportsERC1155);
    }


/* ---------------- ItemNFT721 tests ---------------- */


    function test_item_mint_reverts_for_non_minter() public {
        vm.prank(alice);
        vm.expectRevert();
        items.mintTo(alice, ItemNFT721.ItemType.SABRE_OF_COSSACK);
    }

    function testMintToWithoutRoleReverts() public {
        address user = makeAddr("user");
        vm.expectRevert();
        items.mintTo(user, ItemNFT721.ItemType.SABRE_OF_COSSACK);
    }


    function testBurnNotMarketplaceReverts() public {
        vm.startPrank(alice);
        vm.expectRevert();
        items.burn(1);
        vm.stopPrank();
    }

    function testSupportsInterface() public {
        bool erc721 = items.supportsInterface(type(IERC721).interfaceId);
        bool access = items.supportsInterface(type(IAccessControl).interfaceId);
        assertTrue(erc721 || access);
    }


/* ---------------- MagicToken tests ---------------- */


    function test_magic_mint_reverts_for_non_market() public {
        vm.prank(alice);
        vm.expectRevert();
        magic.mint(alice, 1);
    }


/* ---------------- Marketplace tests ---------------- */


    function test_list_delist_and_purchase_flow() public {
        address seller = bob;
        vm.prank(address(crafting));
        uint256 tokenId = items.mintTo(seller, ItemNFT721.ItemType.SABRE_OF_COSSACK);
        assertEq(items.ownerOf(tokenId), seller);

        vm.prank(seller);
        items.approve(address(marketplace), tokenId);

        vm.prank(seller);
        marketplace.list(tokenId, 100);

        vm.prank(alice);
        vm.expectRevert(bytes("Only owner can unlist"));
        marketplace.delist(tokenId);

        vm.prank(seller);
        marketplace.delist(tokenId);

        vm.prank(seller);
        marketplace.list(tokenId, 50);

        vm.prank(alice);
        marketplace.purchase(tokenId);

        vm.expectRevert();
        items.ownerOf(tokenId);

        assertEq(magic.balanceOf(seller), 50);

        (address s, uint256 p) = marketplace.listings(tokenId);
        assertEq(s, address(0));
        assertEq(p, 0);
    }

    function test_list_delist_and_purchase_flow_additional() public {
        address seller = bob;
        address buyer = alice;

        vm.prank(address(crafting));
        uint256 tokenId = items.mintTo(seller, ItemNFT721.ItemType.SABRE_OF_COSSACK);
        assertEq(items.ownerOf(tokenId), seller);

        vm.prank(seller);
        items.approve(address(marketplace), tokenId);

        vm.prank(buyer);
        vm.expectRevert("Only owner can sell");
        marketplace.list(tokenId, 100);

        vm.prank(seller);
        marketplace.list(tokenId, 100);

        vm.prank(seller);
        vm.expectRevert("Specified item is already listed");
        marketplace.list(tokenId, 200);

        vm.prank(buyer);
        vm.expectRevert("Only owner can unlist");
        marketplace.delist(tokenId);

        vm.prank(seller);
        marketplace.delist(tokenId);

        vm.prank(seller);
        vm.expectRevert("Specified item is not listed");
        marketplace.delist(tokenId);

        vm.prank(seller);
        marketplace.list(tokenId, 50);

        uint256 fakeToken = 9999;
        vm.prank(buyer);
        vm.expectRevert("Specified item is not listed");
        marketplace.purchase(fakeToken);

        vm.prank(seller);
        items.transferFrom(seller, buyer, tokenId);

        vm.prank(buyer);
        vm.expectRevert("Item is already sold");
        marketplace.purchase(tokenId);

    }


    function test_purchase_reverts_if_not_listed_or_already_sold() public {
        address seller = carol;
        vm.prank(address(crafting));
        uint256 tokenId = items.mintTo(seller, ItemNFT721.ItemType.STAFF_OF_THE_ELDER);

        vm.prank(alice);
        vm.expectRevert(bytes("Specified item is not listed"));
        marketplace.purchase(tokenId);

        vm.prank(seller);
        marketplace.list(tokenId, 10);

        vm.prank(seller);
        items.transferFrom(seller, alice, tokenId);


        vm.prank(bob);
        vm.expectRevert(bytes("Item is already sold"));
        marketplace.purchase(tokenId);
    }

    
    
}
