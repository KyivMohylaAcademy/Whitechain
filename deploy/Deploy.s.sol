// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../src/ResourceNFT1155.sol";
import "../src/ItemNFT721.sol";
import "../src/MagicToken.sol";
import "../src/Marketplace.sol";
import "../src/CraftingSearch.sol";

contract Deploy is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address admin = vm.addr(deployerPrivateKey);

        vm.startBroadcast(deployerPrivateKey);

        ResourceNFT1155 res = new ResourceNFT1155(admin);
        ItemNFT721 items = new ItemNFT721(admin);
        MagicToken magic = new MagicToken(admin);
        CraftingSearch craft = new CraftingSearch(admin, res, items);
        Marketplace market = new Marketplace(admin, items, magic);

        // Roles
        res.grantRole(res.MINTER_ROLE(), address(craft));
        res.grantRole(res.BURNER_ROLE(), address(craft));
        items.grantRole(items.MINTER_ROLE(), address(craft));
        items.grantRole(items.BURNER_ROLE(), address(market));
        magic.grantRole(magic.MARKET_ROLE(), address(market));

        console.log("ResourceNFT1155:", address(res));
        console.log("ItemNFT721:", address(items));
        console.log("MagicToken:", address(magic));
        console.log("CraftingSearch:", address(craft));
        console.log("Marketplace:", address(market));

        vm.stopBroadcast();
    }
}
