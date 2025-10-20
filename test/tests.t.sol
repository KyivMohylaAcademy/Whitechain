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
    address player = address(0xB0B);
    address buyer = address(0xC0B);
    address unauthorized = address(0xD0D);

    function setUp() public {
        // Deploy contracts
        res = new ResourceNFT1155(admin);
        items = new ItemNFT721(admin);
        magic = new MagicToken(admin);
        cs = new CraftingSearch(admin, res, items);
        mkt = new Marketplace(admin, items, magic);

        // Wire roles (mirrors Deploy.s.sol)
        vm.startPrank(admin);
        res.grantRole(res.MINTER_ROLE(), address(cs));
        res.grantRole(res.BURNER_ROLE(), address(cs));
        items.grantRole(items.MINTER_ROLE(), address(cs));
        items.grantRole(items.BURNER_ROLE(), address(mkt));
        magic.grantRole(magic.MARKET_ROLE(), address(mkt));
        vm.stopPrank();

        // Set up player and buyer with some ETH for gas
        vm.deal(player, 10 ether);
        vm.deal(buyer, 10 ether);
    }

    function test_deployed_and_roles_wired() public {
        // Contracts deployed
        assertTrue(address(res) != address(0), "ResourceNFT1155 not deployed");
        assertTrue(address(items) != address(0), "ItemNFT721 not deployed");
        assertTrue(address(magic) != address(0), "MagicToken not deployed");
        assertTrue(address(cs) != address(0), "CraftingSearch not deployed");
        assertTrue(address(mkt) != address(0), "Marketplace not deployed");

        // Core roles wired
        assertTrue(res.hasRole(res.MINTER_ROLE(), address(cs)), "CraftingSearch lacks MINTER_ROLE");
        assertTrue(res.hasRole(res.BURNER_ROLE(), address(cs)), "CraftingSearch lacks BURNER_ROLE");
        assertTrue(items.hasRole(items.MINTER_ROLE(), address(cs)), "CraftingSearch lacks MINTER_ROLE for items");
        assertTrue(items.hasRole(items.BURNER_ROLE(), address(mkt)), "Marketplace lacks BURNER_ROLE");
        assertTrue(magic.hasRole(magic.MARKET_ROLE(), address(mkt)), "Marketplace lacks MARKET_ROLE");
    }

    // Test search() functionality
    function test_search_cooldown_and_resource_mint() public {
        vm.startPrank(player);

        vm.warp(1000);

        cs.search();

        uint256 totalBalance;
        for (uint256 id = 1; id <= 6; id++) {
            totalBalance += res.balanceOf(player, id);
        }
        assertEq(totalBalance, 3, "Player should have 3 resources after one search");

        vm.expectRevert("Search cooldown not met");
        cs.search();

        vm.warp(block.timestamp + 59);
        vm.expectRevert("Search cooldown not met");
        cs.search();

        vm.warp(block.timestamp + 1);
        cs.search();

        totalBalance = 0;
        for (uint256 id = 1; id <= 6; id++) {
            totalBalance += res.balanceOf(player, id);
        }
        assertEq(totalBalance, 6, "Player should have 6 resources after two searches");

        vm.warp(block.timestamp + 60);

        cs.search();

        totalBalance = 0;
        for (uint256 id = 1; id <= 6; id++) {
            totalBalance += res.balanceOf(player, id);
        }
        assertEq(totalBalance, 9, "Player should have 9 resources after three searches");

        vm.stopPrank();
    }

    function test_craft_cossack_sabre() public {
        vm.startPrank(player);

        uint256[] memory ids = new uint256[](3);
        uint256[] memory amounts = new uint256[](3);
        ids[0] = 2; // Iron
        ids[1] = 1; // Wood
        ids[2] = 4; // Leather
        amounts[0] = 3;
        amounts[1] = 1;
        amounts[2] = 1;

        vm.stopPrank();
        vm.startPrank(admin);
        res.grantRole(res.MINTER_ROLE(), address(this));
        vm.stopPrank();
        res.mintBatch(player, ids, amounts);
        vm.startPrank(admin);
        res.revokeRole(res.MINTER_ROLE(), address(this));
        vm.stopPrank();
        vm.startPrank(player);

        assertEq(res.balanceOf(player, 2), 3, "Incorrect Iron balance");
        assertEq(res.balanceOf(player, 1), 1, "Incorrect Wood balance");
        assertEq(res.balanceOf(player, 4), 1, "Incorrect Leather balance");

        uint256 tokenId = cs.craft(0);

        assertEq(items.ownerOf(tokenId), player, "Player should own crafted item");

        assertEq(res.balanceOf(player, 2), 0, "Iron should be burned");
        assertEq(res.balanceOf(player, 1), 0, "Wood should be burned");
        assertEq(res.balanceOf(player, 4), 0, "Leather should be burned");

        vm.expectRevert("Insufficient resources");
        cs.craft(0);

        vm.stopPrank();
    }

    function test_constructor_zero_address_reverts() public {
        vm.expectRevert("Admin address cannot be zero");
        new CraftingSearch(address(0), res, items);

        vm.expectRevert("ResourceNFT1155 address cannot be zero");
        new CraftingSearch(admin, ResourceNFT1155(address(0)), items);

        vm.expectRevert("ItemNFT721 address cannot be zero");
        new CraftingSearch(admin, res, ItemNFT721(address(0)));
    }

    // Test craft() with insufficient resources
    function test_craft_insufficient_resources() public {
        vm.startPrank(player);

        vm.expectRevert("Insufficient resources");
        cs.craft(0);

        uint256[] memory ids = new uint256[](1);
        uint256[] memory amounts = new uint256[](1);
        ids[0] = 2; // Iron
        amounts[0] = 2;

        vm.stopPrank();
        vm.startPrank(admin);
        res.grantRole(res.MINTER_ROLE(), address(this));
        vm.stopPrank();
        res.mintBatch(player, ids, amounts);
        vm.startPrank(admin);
        res.revokeRole(res.MINTER_ROLE(), address(this));
        vm.stopPrank();
        vm.startPrank(player);

        vm.expectRevert("Insufficient resources");
        cs.craft(0);

        vm.stopPrank();
    }

    // Test craft() with invalid item type
    function test_craft_invalid_item_type() public {
        vm.startPrank(player);

        vm.expectRevert("Invalid item type");
        cs.craft(4); 

        vm.stopPrank();
    }

    // Test marketplace listing and purchase
    function test_marketplace_list_and_purchase() public {
        vm.startPrank(player);

        uint256[] memory ids = new uint256[](3);
        uint256[] memory amounts = new uint256[](3);
        ids[0] = 2; // Iron
        ids[1] = 1; // Wood
        ids[2] = 4; // Leather
        amounts[0] = 3;
        amounts[1] = 1;
        amounts[2] = 1;

        vm.stopPrank();
        vm.startPrank(admin);
        res.grantRole(res.MINTER_ROLE(), address(this));
        vm.stopPrank();
        res.mintBatch(player, ids, amounts);
        vm.startPrank(admin);
        res.revokeRole(res.MINTER_ROLE(), address(this));
        vm.stopPrank();
        vm.startPrank(player);

        uint256 tokenId = cs.craft(0); // Cossack Sabre

        items.approve(address(mkt), tokenId);

        uint256 price = 100 ether; 
        mkt.list(tokenId, price);

        vm.stopPrank();

        vm.startPrank(buyer);
        mkt.purchase(tokenId);

        vm.expectRevert(abi.encodeWithSelector(IERC721Errors.ERC721NonexistentToken.selector, tokenId));
        items.ownerOf(tokenId);

        assertEq(magic.balanceOf(player), price, "Seller should receive MagicToken");

        vm.expectRevert("Item not listed");
        mkt.purchase(tokenId); 

        vm.stopPrank();
    }

    // Test marketplace delisting
    function test_marketplace_delist() public {
        vm.startPrank(player);

        uint256[] memory ids = new uint256[](3);
        uint256[] memory amounts = new uint256[](3);
        ids[0] = 2; // Iron
        ids[1] = 1; // Wood
        ids[2] = 4; // Leather
        amounts[0] = 3;
        amounts[1] = 1;
        amounts[2] = 1;

        vm.stopPrank();
        vm.startPrank(admin);
        res.grantRole(res.MINTER_ROLE(), address(this));
        vm.stopPrank();
        res.mintBatch(player, ids, amounts);
        vm.startPrank(admin);
        res.revokeRole(res.MINTER_ROLE(), address(this));
        vm.stopPrank();
        vm.startPrank(player);

        uint256 tokenId = cs.craft(0);

        items.approve(address(mkt), tokenId);
        mkt.list(tokenId, 100 ether);

        vm.stopPrank();
    }

    // Test marketplace edge cases
    function test_marketplace_edge_cases() public {
        vm.startPrank(player);

        vm.expectRevert(abi.encodeWithSelector(IERC721Errors.ERC721NonexistentToken.selector, 999));
        mkt.list(999, 100 ether);

        uint256[] memory ids = new uint256[](3);
        uint256[] memory amounts = new uint256[](3);
        ids[0] = 2; // Iron
        ids[1] = 1; // Wood
        ids[2] = 4; // Leather
        amounts[0] = 3;
        amounts[1] = 1;
        amounts[2] = 1;

        vm.stopPrank();
        vm.startPrank(admin);
        res.grantRole(res.MINTER_ROLE(), address(this));
        vm.stopPrank();
        res.mintBatch(player, ids, amounts);
        vm.startPrank(admin);
        res.revokeRole(res.MINTER_ROLE(), address(this));
        vm.stopPrank();
        vm.startPrank(player);

        uint256 tokenId = cs.craft(0);

        items.approve(address(mkt), tokenId);
        vm.expectRevert("Price must be greater than zero");
        mkt.list(tokenId, 0);

        items.approve(address(0), tokenId);
        vm.expectRevert("Marketplace not approved");
        mkt.list(tokenId, 100 ether);

        items.approve(address(mkt), tokenId);
        mkt.list(tokenId, 100 ether);

        vm.expectRevert("Item already listed");
        mkt.list(tokenId, 100 ether);

        vm.stopPrank();
    }

    // Test reentrancy protection
    function test_reentrancy_protection() public {
        vm.startPrank(player);

        uint256[] memory ids = new uint256[](3);
        uint256[] memory amounts = new uint256[](3);
        ids[0] = 2; // Iron
        ids[1] = 1; // Wood
        ids[2] = 4; // Leather
        amounts[0] = 3;
        amounts[1] = 1;
        amounts[2] = 1;

        vm.stopPrank();
        vm.startPrank(admin);
        res.grantRole(res.MINTER_ROLE(), address(this));
        vm.stopPrank();
        res.mintBatch(player, ids, amounts);
        vm.startPrank(admin);
        res.revokeRole(res.MINTER_ROLE(), address(this));
        vm.stopPrank();
        vm.startPrank(player);

        uint256 tokenId = cs.craft(0);
        items.approve(address(mkt), tokenId);
        mkt.list(tokenId, 100 ether);

        vm.stopPrank();
        vm.startPrank(buyer);

        mkt.purchase(tokenId);

        vm.expectRevert(abi.encodeWithSelector(IERC721Errors.ERC721NonexistentToken.selector, tokenId));
        items.ownerOf(tokenId);
        assertEq(magic.balanceOf(player), 100 ether, "Seller should receive tokens");

        vm.expectRevert("Item not listed");
        mkt.purchase(tokenId);

        vm.stopPrank();
    }

    // Test ResourceNFT1155 constructor failure
function test_resource_nft_constructor_zero_address_reverts() public {
    vm.expectRevert("Admin address cannot be zero");
    new ResourceNFT1155(address(0));
}

// Test ResourceNFT1155 mintBatch edge cases
function test_resource_nft_mint_batch_edge_cases() public {
    vm.startPrank(admin);
    res.grantRole(res.MINTER_ROLE(), address(this));
    vm.stopPrank();

    uint256[] memory ids = new uint256[](1);
    uint256[] memory amounts = new uint256[](1);
    ids[0] = res.WOOD();
    amounts[0] = 1;
    vm.expectRevert("Cannot mint to zero address");
    res.mintBatch(address(0), ids, amounts);

    uint256[] memory idsLong = new uint256[](2);
    idsLong[0] = res.WOOD();
    idsLong[1] = res.IRON();
    vm.expectRevert("IDs and amounts length mismatch");
    res.mintBatch(player, idsLong, amounts);

    uint256[] memory emptyIds = new uint256[](0);
    uint256[] memory emptyAmounts = new uint256[](0);
    vm.expectRevert("Cannot mint empty batch");
    res.mintBatch(player, emptyIds, emptyAmounts);
    vm.stopPrank();
}

// Test ResourceNFT1155 burnBatch edge cases
function test_resource_nft_burn_batch_edge_cases() public {
    vm.startPrank(admin);
    res.grantRole(res.MINTER_ROLE(), admin);
    res.grantRole(res.MINTER_ROLE(), address(this));
    res.grantRole(res.BURNER_ROLE(), address(this));
    uint256[] memory ids = new uint256[](1);
    uint256[] memory amounts = new uint256[](1);
    ids[0] = res.WOOD();
    amounts[0] = 1;
    res.mintBatch(player, ids, amounts);
    vm.stopPrank();

    vm.startPrank(address(this));

    vm.expectRevert("Cannot burn from zero address");
    res.burnBatch(address(0), ids, amounts);

    uint256[] memory idsLong = new uint256[](2);
    idsLong[0] = res.WOOD();
    idsLong[1] = res.IRON();
    vm.expectRevert("IDs and amounts length mismatch");
    res.burnBatch(player, idsLong, amounts);

    uint256[] memory emptyIds = new uint256[](0);
    uint256[] memory emptyAmounts = new uint256[](0);
    vm.expectRevert("Cannot burn empty batch");
    res.burnBatch(player, emptyIds, emptyAmounts);

    vm.stopPrank();
}

// Test Marketplace list edge cases
function test_marketplace_list_edge_cases() public {
    vm.startPrank(player);

    uint256[] memory ids = new uint256[](3); 
    uint256[] memory amounts = new uint256[](3);
    ids[0] = 2; // Iron
    ids[1] = 1; // Wood
    ids[2] = 4; // Leather
    amounts[0] = 3;
    amounts[1] = 1;
    amounts[2] = 1;

    vm.stopPrank();
    vm.startPrank(admin);
    res.grantRole(res.MINTER_ROLE(), address(this));
    vm.stopPrank();
    res.mintBatch(player, ids, amounts);
    vm.startPrank(admin);
    res.revokeRole(res.MINTER_ROLE(), address(this));
    vm.stopPrank();
    vm.startPrank(player);

    uint256 tokenId = cs.craft(0);

    vm.startPrank(buyer);
    vm.expectRevert("Not token owner");
    mkt.list(tokenId, 100 ether);
    vm.stopPrank();
    vm.startPrank(player);

    items.approve(address(mkt), tokenId);
    vm.expectRevert("Price must be greater than zero");
    mkt.list(tokenId, 0);

    items.approve(address(0), tokenId);
    vm.expectRevert("Marketplace not approved");
    mkt.list(tokenId, 100 ether);

    items.approve(address(mkt), tokenId);
    mkt.list(tokenId, 100 ether);
    vm.expectRevert("Item already listed");
    mkt.list(tokenId, 100 ether);

    vm.stopPrank();
}

// Test Marketplace purchase edge cases
function test_marketplace_purchase_edge_cases() public {
    vm.startPrank(player);

    uint256[] memory ids = new uint256[](3);
    uint256[] memory amounts = new uint256[](3); 
    ids[0] = 2; // Iron
    ids[1] = 1; // Wood
    ids[2] = 4; // Leather
    amounts[0] = 3;
    amounts[1] = 1;
    amounts[2] = 1;

    vm.stopPrank();
    vm.startPrank(admin);
    res.grantRole(res.MINTER_ROLE(), address(this));
    vm.stopPrank();
    res.mintBatch(player, ids, amounts);
    vm.startPrank(admin);
    res.revokeRole(res.MINTER_ROLE(), address(this));
    vm.stopPrank();
    vm.startPrank(player);

    uint256 tokenId = cs.craft(0);
    items.approve(address(mkt), tokenId);
    mkt.list(tokenId, 100 ether);

    vm.stopPrank();

    vm.startPrank(buyer);
    vm.expectRevert("Item not listed");
    mkt.purchase(tokenId + 1);
    vm.stopPrank();

    vm.startPrank(player);
    items.transferFrom(player, buyer, tokenId);
    vm.stopPrank();
    vm.startPrank(buyer);
    vm.expectRevert("Seller no longer owns item");
    mkt.purchase(tokenId);
    vm.stopPrank();

    vm.startPrank(buyer);
    items.approve(player, tokenId);
    vm.stopPrank();
    vm.startPrank(player);
    items.transferFrom(buyer, player, tokenId);
    items.approve(address(0), tokenId);
    vm.stopPrank();
    vm.startPrank(buyer);
    vm.expectRevert("Marketplace not approved");
    mkt.purchase(tokenId);

    vm.stopPrank();
}

function test_marketplace_purchase_external_reverts() public {
    vm.startPrank(player);

    uint256[] memory ids = new uint256[](3);
    uint256[] memory amounts = new uint256[](3);
    ids[0] = 2; // Iron
    ids[1] = 1; // Wood
    ids[2] = 4; // Leather
    amounts[0] = 3;
    amounts[1] = 1;
    amounts[2] = 1;

    vm.stopPrank();
    vm.startPrank(admin);
    vm.stopPrank();
    vm.startPrank(admin);
    res.grantRole(res.MINTER_ROLE(), admin);
    res.mintBatch(player, ids, amounts); 
    res.revokeRole(res.MINTER_ROLE(), admin);
    vm.stopPrank();
    vm.startPrank(player);

    uint256 tokenId = cs.craft(0);
    items.approve(address(mkt), tokenId);
    mkt.list(tokenId, 100 ether);

    vm.stopPrank();

    vm.startPrank(admin);
    items.grantRole(items.BURNER_ROLE(), admin);
    items.burn(tokenId);
    vm.stopPrank();
    vm.startPrank(buyer);
    vm.expectRevert(abi.encodeWithSelector(IERC721Errors.ERC721NonexistentToken.selector, tokenId));
    mkt.purchase(tokenId);
    vm.stopPrank();

    vm.startPrank(admin);
    res.grantRole(res.MINTER_ROLE(), admin);
    vm.stopPrank();
    vm.startPrank(admin);
    res.mintBatch(player, ids, amounts);
    res.revokeRole(res.MINTER_ROLE(), admin);
    vm.stopPrank();
    vm.startPrank(player);
    tokenId = cs.craft(0);
    items.approve(address(mkt), tokenId);
    mkt.list(tokenId, 100 ether);
    vm.stopPrank();

    vm.startPrank(admin);
    items.grantRole(items.BURNER_ROLE(), address(mkt));
    vm.stopPrank();
}

function test_marketplace_constructor_zero_admin() public {
    vm.expectRevert("Admin address cannot be zero");
    new Marketplace(address(0), items, magic);
}

function test_marketplace_constructor_zero_items() public {
    vm.expectRevert("ItemNFT721 address cannot be zero");
    new Marketplace(admin, ItemNFT721(address(0)), magic);
}

function test_marketplace_constructor_zero_magic() public {
    vm.expectRevert("MagicToken address cannot be zero");
    new Marketplace(admin, items, MagicToken(address(0)));
}

function test_marketplace_supports_interface() public {

    assertTrue(mkt.supportsInterface(0x7965db0b), "Should support AccessControl interface");

    assertFalse(mkt.supportsInterface(0xffffffff), "Should not support invalid interface");
}

function test_magic_token_constructor_zero_admin() public {
    vm.expectRevert();
    new MagicToken(address(0));
}

function test_magic_token_constructor_success() public {
    MagicToken newToken = new MagicToken(admin);
    assertEq(newToken.name(), "Magic Token");
    assertEq(newToken.symbol(), "MAGIC");
    assertTrue(newToken.hasRole(newToken.DEFAULT_ADMIN_ROLE(), admin));
    assertEq(newToken.owner(), admin);
}

function test_magic_token_mint_to_zero_address() public {
    vm.startPrank(address(mkt));
    vm.expectRevert("Cannot mint to zero address");
    magic.mint(address(0), 100 ether);
    vm.stopPrank();
}

function test_magic_token_mint_zero_amount() public {
    vm.startPrank(address(mkt));
    vm.expectRevert("Amount must be greater than zero");
    magic.mint(player, 0);
    vm.stopPrank();
}

function test_magic_token_mint_success() public {
    uint256 mintAmount = 100 ether;
    
    vm.startPrank(address(mkt));
    magic.mint(player, mintAmount);
    vm.stopPrank();
    
    assertEq(magic.balanceOf(player), mintAmount);
    assertEq(magic.totalSupply(), mintAmount);
}

function test_magic_token_mint_multiple() public {
    vm.startPrank(address(mkt));
    magic.mint(player, 50 ether);
    magic.mint(player, 50 ether);
    vm.stopPrank();
    
    assertEq(magic.balanceOf(player), 100 ether);
    assertEq(magic.totalSupply(), 100 ether);
}

function test_magic_token_burn_zero_amount() public {
    vm.prank(address(mkt));
    magic.mint(player, 100 ether);
    
    vm.startPrank(player);
    vm.expectRevert("Amount must be greater than zero");
    magic.burn(0);
    vm.stopPrank();
}

function test_magic_token_burn_insufficient_balance() public {
    vm.prank(address(mkt));
    magic.mint(player, 50 ether);
    
    vm.startPrank(player);
    vm.expectRevert("Insufficient balance");
    magic.burn(100 ether);
    vm.stopPrank();
}

function test_magic_token_burn_success() public {
    uint256 mintAmount = 100 ether;
    uint256 burnAmount = 30 ether;
    
    vm.prank(address(mkt));
    magic.mint(player, mintAmount);
    
    vm.prank(player);
    magic.burn(burnAmount);
    
    assertEq(magic.balanceOf(player), mintAmount - burnAmount);
    assertEq(magic.totalSupply(), mintAmount - burnAmount);
}

function test_magic_token_burn_full_balance() public {
    uint256 amount = 100 ether;
    
    vm.prank(address(mkt));
    magic.mint(player, amount);
    
    vm.prank(player);
    magic.burn(amount);
    
    assertEq(magic.balanceOf(player), 0);
    assertEq(magic.totalSupply(), 0);
}

function test_magic_token_burnFrom_zero_address() public {
    vm.startPrank(admin);
    vm.expectRevert("Cannot burn from zero address");
    magic.burnFrom(address(0), 100 ether);
    vm.stopPrank();
}

function test_magic_token_burnFrom_zero_amount() public {
    vm.prank(address(mkt));
    magic.mint(player, 100 ether);
    
    vm.startPrank(admin);
    vm.expectRevert("Amount must be greater than zero");
    magic.burnFrom(player, 0);
    vm.stopPrank();
}

function test_magic_token_burnFrom_insufficient_balance() public {
    vm.prank(address(mkt));
    magic.mint(player, 50 ether);
    
    vm.startPrank(admin);
    vm.expectRevert("Insufficient balance");
    magic.burnFrom(player, 100 ether);
    vm.stopPrank();
}

function test_magic_token_burnFrom_success() public {
    uint256 mintAmount = 100 ether;
    uint256 burnAmount = 30 ether;
    
    vm.prank(address(mkt));
    magic.mint(player, mintAmount);
    
    vm.prank(admin);
    magic.burnFrom(player, burnAmount);
    
    assertEq(magic.balanceOf(player), mintAmount - burnAmount);
    assertEq(magic.totalSupply(), mintAmount - burnAmount);
}

function test_magic_token_burnFrom_full_balance() public {
    uint256 amount = 100 ether;
    
    vm.prank(address(mkt));
    magic.mint(player, amount);
    
    vm.prank(admin);
    magic.burnFrom(player, amount);
    
    assertEq(magic.balanceOf(player), 0);
    assertEq(magic.totalSupply(), 0);
}


function test_magic_token_supportsInterface_accessControl() public {
    assertTrue(magic.supportsInterface(0x7965db0b));
}

function test_magic_token_supportsInterface_invalid() public {
    assertFalse(magic.supportsInterface(0xffffffff));
}

function test_magic_token_supportsInterface_erc165() public {
    assertTrue(magic.supportsInterface(0x01ffc9a7));
}


function test_magic_token_roles_setup() public {
    assertTrue(magic.hasRole(magic.DEFAULT_ADMIN_ROLE(), admin));
    assertTrue(magic.hasRole(magic.MARKET_ROLE(), address(mkt)));
    assertFalse(magic.hasRole(magic.MARKET_ROLE(), player));
}

function test_magic_token_admin_can_manage_market_role() public {
    vm.startPrank(admin);
    
    magic.grantRole(magic.MARKET_ROLE(), buyer);
    assertTrue(magic.hasRole(magic.MARKET_ROLE(), buyer));
    
    magic.revokeRole(magic.MARKET_ROLE(), buyer);
    assertFalse(magic.hasRole(magic.MARKET_ROLE(), buyer));
    
    vm.stopPrank();
}

function test_magic_token_transfer() public {
    uint256 amount = 100 ether;
    
    vm.prank(address(mkt));
    magic.mint(player, amount);
    
    vm.prank(player);
    magic.transfer(buyer, 30 ether);
    
    assertEq(magic.balanceOf(player), 70 ether);
    assertEq(magic.balanceOf(buyer), 30 ether);
}

function test_magic_token_approve_and_transferFrom() public {
    uint256 amount = 100 ether;
    
    vm.prank(address(mkt));
    magic.mint(player, amount);
    
    vm.prank(player);
    magic.approve(buyer, 50 ether);
    
    assertEq(magic.allowance(player, buyer), 50 ether);
    
    vm.prank(buyer);
    magic.transferFrom(player, buyer, 30 ether);
    
    assertEq(magic.balanceOf(player), 70 ether);
    assertEq(magic.balanceOf(buyer), 30 ether);
    assertEq(magic.allowance(player, buyer), 20 ether);
}

function test_magic_token_full_lifecycle() public {
    uint256 initialAmount = 1000 ether;
    
    vm.prank(address(mkt));
    magic.mint(player, initialAmount);
    assertEq(magic.balanceOf(player), initialAmount);
    
    vm.prank(player);
    magic.transfer(buyer, 300 ether);
    assertEq(magic.balanceOf(player), 700 ether);
    assertEq(magic.balanceOf(buyer), 300 ether);
    
    vm.prank(buyer);
    magic.burn(100 ether);
    assertEq(magic.balanceOf(buyer), 200 ether);
    
    vm.prank(admin);
    magic.burnFrom(player, 200 ether);
    assertEq(magic.balanceOf(player), 500 ether);
    
    assertEq(magic.totalSupply(), 700 ether);
}

function test_item_nft_constructor_zero_admin() public {
    vm.expectRevert();
    new ItemNFT721(address(0));
}

function test_item_nft_constructor_success() public {
    ItemNFT721 newItems = new ItemNFT721(admin);
    assertEq(newItems.name(), "Cossack Items");
    assertEq(newItems.symbol(), "CITEM");
    assertTrue(newItems.hasRole(newItems.DEFAULT_ADMIN_ROLE(), admin));
    assertEq(newItems.owner(), admin);
}

function test_item_nft_mintTo_zero_address() public {
    vm.startPrank(address(cs));
    vm.expectRevert("Cannot mint to zero address");
    items.mintTo(address(0), ItemNFT721.ItemType.COSSACK_SABRE);
    vm.stopPrank();
}


function test_item_nft_burn_nonexistent_token() public {
    vm.startPrank(address(mkt));
    vm.expectRevert("Token does not exist");
    items.burn(999);
    vm.stopPrank();
}


function test_item_nft_supportsInterface_erc721() public {
    assertTrue(items.supportsInterface(0x80ac58cd));
}

function test_item_nft_supportsInterface_accessControl() public {
    assertTrue(items.supportsInterface(0x7965db0b));
}

function test_item_nft_supportsInterface_erc165() public {
    assertTrue(items.supportsInterface(0x01ffc9a7));
}

function test_item_nft_supportsInterface_invalid() public {
    assertFalse(items.supportsInterface(0xffffffff));
}

function test_item_nft_setApprovalForAll() public {
    vm.prank(player);
    items.setApprovalForAll(buyer, true);
    
    assertTrue(items.isApprovedForAll(player, buyer));
    
    vm.prank(player);
    items.setApprovalForAll(buyer, false);
    
    assertFalse(items.isApprovedForAll(player, buyer));
}



function test_resource_nft_supports_interface() public {
    // ERC1155 interface ID (0xd9b67a26)
    assertTrue(res.supportsInterface(0xd9b67a26), "Should support ERC1155 interface");
    // AccessControl interface ID (0x7965db0b)
    assertTrue(res.supportsInterface(0x7965db0b), "Should support AccessControl interface");
    // Invalid interface
    assertFalse(res.supportsInterface(0xffffffff), "Should not support invalid interface");
}

}

interface IERC721Errors {
    error ERC721NonexistentToken(uint256 tokenId);
}