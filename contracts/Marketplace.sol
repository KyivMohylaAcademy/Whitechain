// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ItemSabre721} from "./ItemSabre721.sol";
import {ItemStaff721} from "./ItemStaff721.sol";
import {MagicToken} from "./MagicToken.sol";

/**
 * @title Marketplace
 * @notice Продаж предметів за MagicToken.
 *         За дизайном задачі: під час "купівлі" предмет СПАЛЮЄТЬСЯ, а продавець отримує MagicToken.
 *         (Модель buyback/конвертації предмета в токени, без стороннього покупця)
 * @dev Має роль BURNER у кожному Item*721 та MINTER у MagicToken.
 */
contract Marketplace {
    MagicToken public immutable magic;
    ItemSabre721 public immutable sabre;
    ItemStaff721 public immutable staff;

    // Фіксовані прайси у MAGIC для кожного типу предмета (можна змінити адміном поза ТЗ, але тут — константи)
    uint256 public sabrePrice;
    uint256 public staffPrice;

    address public immutable admin;

    event Sold(address indexed seller, address indexed nft, uint256 indexed tokenId, uint256 payout);

    constructor(
        address magic_,
        address sabre_,
        address staff_,
        uint256 sabrePrice_,
        uint256 staffPrice_
    ) {
        magic = MagicToken(magic_);
        sabre = ItemSabre721(sabre_);
        staff = ItemStaff721(staff_);

        sabrePrice = sabrePrice_;
        staffPrice = staffPrice_;

        admin = msg.sender;
    }

    /// @notice (опціонально) оновити ціни, якщо захочеш у майбутньому
    function setPrices(uint256 newSabrePrice, uint256 newStaffPrice) external {
        require(msg.sender == admin, "Only admin");
        sabrePrice = newSabrePrice;
        staffPrice = newStaffPrice;
    }

    /**
     * @notice Продати шаблю за MAGIC (предмет буде спалений).
     * @dev Викликає burn на ItemSabre721 та mint на MagicToken.
     */
    function sellSabre(uint256 tokenId) external {
        // Перевірити, що продавець — власник токена
        require(sabre.ownerOf(tokenId) == msg.sender, "Not token owner");

        // Маркетплейс має роль BURNER у ItemSabre721 → можемо спалити напряму
        sabre.burn(tokenId);

        // Нарахувати винагороду продавцю
        magic.mint(msg.sender, sabrePrice);

        emit Sold(msg.sender, address(sabre), tokenId, sabrePrice);
    }

    /**
     * @notice Продати посох за MAGIC (предмет буде спалений).
     * @dev Викликає burn на ItemStaff721 та mint на MagicToken.
     */
    function sellStaff(uint256 tokenId) external {
        require(staff.ownerOf(tokenId) == msg.sender, "Not token owner");
        staff.burn(tokenId);
        magic.mint(msg.sender, staffPrice);
        emit Sold(msg.sender, address(staff), tokenId, staffPrice);
    }
}
