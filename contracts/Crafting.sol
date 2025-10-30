// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ResourceNFT1155} from "./ResourceNFT1155.sol";
import {ItemSabre721} from "./ItemSabre721.sol";
import {ItemStaff721} from "./ItemStaff721.sol";

/**
 * @title Crafting
 * @notice Крафт предметів з ресурсів. Під час крафту ресурси (1155) спалюються, предмет (721) мінтиться.
 * @dev Має роль BURNER у ResourceNFT1155 та MINTER у кожному Item*721.
 */
contract Crafting {
    ResourceNFT1155 public immutable resources;
    ItemSabre721 public immutable sabre;
    ItemStaff721 public immutable staff;

    // Айді ресурсів
    uint256 private constant WOOD    = 0;
    uint256 private constant IRON    = 1;
    uint256 private constant GOLD    = 2;
    uint256 private constant LEATHER = 3;
    uint256 private constant STONE   = 4;
    uint256 private constant DIAMOND = 5;

    constructor(address resources_, address sabre_, address staff_) {
        resources = ResourceNFT1155(resources_);
        sabre = ItemSabre721(sabre_);
        staff = ItemStaff721(staff_);
    }

    /**
     * @notice Крафт "Шабля козака"
     * @dev Рецепт: 3× IRON, 1× WOOD, 1× LEATHER
     */
    function craftSabre() external returns (uint256 tokenId) {
        uint256[] memory ids = new uint256[](3);
        uint256[] memory amts = new uint256[](3);

        ids[0] = IRON;    amts[0] = 3;
        ids[1] = WOOD;    amts[1] = 1;
        ids[2] = LEATHER; amts[2] = 1;

        resources.burnBatchFrom(msg.sender, ids, amts);
        tokenId = sabre.mintTo(msg.sender);
    }

    /**
     * @notice Крафт "Посох старійшини"
     * @dev Рецепт: 2× WOOD, 1× GOLD, 1× DIAMOND
     */
    function craftStaff() external returns (uint256 tokenId) {
        uint256[] memory ids = new uint256[](3);
        uint256[] memory amts = new uint256[](3);

        ids[0] = WOOD;    amts[0] = 2;
        ids[1] = GOLD;    amts[1] = 1;
        ids[2] = DIAMOND; amts[2] = 1;

        resources.burnBatchFrom(msg.sender, ids, amts);
        tokenId = staff.mintTo(msg.sender);
    }
}
