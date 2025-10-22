// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import "forge-std/console2.sol";

import {ResourceNFT1155} from "../src/ResourceNFT1155.sol";
import {ItemNFT721} from "../src/ItemNFT721.sol";
import {MagicToken} from "../src/MagicToken.sol";
import {CraftingSearch} from "../src/CraftingSearch.sol";
import {Marketplace} from "../src/Marketplace.sol";

/**
 * @dev Minimal deploy only. Grants core roles but leaves business rules to you.
 */
contract Deploy is Script {
    function run() external {
        uint256 pk = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(pk);

        address admin = vm.addr(pk);

        // Deploy baseline contracts
        ResourceNFT1155 res = new ResourceNFT1155(admin);
        ItemNFT721 items = new ItemNFT721(admin);
        MagicToken magic = new MagicToken(admin);
        CraftingSearch cs = new CraftingSearch(admin, res, items);
        Marketplace mkt = new Marketplace(admin, items, magic);

        // Grant roles for future flows (you will use them when implementing logic)
        res.grantRole(res.MINTER_ROLE(), address(cs));
        res.grantRole(res.BURNER_ROLE(), address(cs));

        items.grantRole(items.MINTER_ROLE(), address(cs));
        items.grantRole(items.BURNER_ROLE(), address(mkt));

        magic.grantRole(magic.MARKET_ROLE(), address(mkt));

        cs.setRecipe(1, asArray(2,1,4), asArray(3,1,1));
        cs.setRecipe(2, asArray(1,3,6), asArray(2,1,1));
        cs.setRecipe(3, asArray(4,2,3), asArray(4,2,1));
        cs.setRecipe(4, asArray(2,3,6), asArray(4,2,2));

        vm.stopBroadcast();

        console2.log("ResourceNFT1155:", address(res));
        console2.log("ItemNFT721     :", address(items));
        console2.log("MagicToken     :", address(magic));
        console2.log("CraftingSearch :", address(cs));
        console2.log("Marketplace    :", address(mkt));
        console2.log("Admin          :", admin);
    }

    function asArray(uint256 a, uint256 b, uint256 c) internal pure returns (uint256[] memory arr) {
        arr = new uint256[](3);
        arr[0] = a;
        arr[1] = b;
        arr[2] = c;
    }

    function asArray(uint256 a, uint256 b) internal pure returns (uint256[] memory arr) {
        arr = new uint256[](2);
        arr[0] = a;
        arr[1] = b;
    }
}
