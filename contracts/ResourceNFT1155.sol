// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ERC1155} from "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title ResourceNFT1155
 * @notice ERC1155 для базових ресурсів гри (Wood, Iron, Gold, Leather, Stone, Diamond).
 *         Мінт дозволено лише контракту Search (MINTER_ROLE).
 *         Спалення дозволено лише контракту Crafting (BURNER_ROLE).
 * @dev Прямий mint/burn ззовні заборонений.
 */
contract ResourceNFT1155 is ERC1155, AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE"); // Search
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE"); // Crafting

    // Ідентифікатори ресурсів
    uint256 public constant WOOD    = 0;
    uint256 public constant IRON    = 1;
    uint256 public constant GOLD    = 2;
    uint256 public constant LEATHER = 3;
    uint256 public constant STONE   = 4;
    uint256 public constant DIAMOND = 5;

    /**
     * @param admin Адмін ролей (зазвичай деплойер або постдеплой-скрипт).
     * @param uri_ Базова URI схема для метаданих.
     */
    constructor(address admin, string memory uri_) ERC1155(uri_) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    /**
     * @notice Мінт одиночного ресурсу гравцю.
     * @dev Викликається лише Search, який має MINTER_ROLE.
     */
    function mintTo(address to, uint256 id, uint256 amount) external onlyRole(MINTER_ROLE) {
        _mint(to, id, amount, "");
    }

    /**
     * @notice Мінт батчем кількох ресурсів.
     * @dev Викликається лише Search.
     */
    function mintBatchTo(address to, uint256[] calldata ids, uint256[] calldata amounts)
        external
        onlyRole(MINTER_ROLE)
    {
        _mintBatch(to, ids, amounts, "");
    }

    /**
     * @notice Спалити ресурс у гравця (для крафту).
     * @dev Викликається лише Crafting, який має BURNER_ROLE.
     */
    function burnFrom(address from, uint256 id, uint256 amount) external onlyRole(BURNER_ROLE) {
        _burn(from, id, amount);
    }

    /**
     * @notice Спалити батчем.
     * @dev Викликається лише Crafting.
     */
    function burnBatchFrom(address from, uint256[] calldata ids, uint256[] calldata amounts)
        external
        onlyRole(BURNER_ROLE)
    {
        _burnBatch(from, ids, amounts);
    }

    function supportsInterface(bytes4 interfaceId)
    public
    view
    override(ERC1155, AccessControl)
    returns (bool)
{
    return super.supportsInterface(interfaceId);
}
}
