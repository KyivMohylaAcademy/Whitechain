// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ResourceNFT1155} from "./ResourceNFT1155.sol";

/**
 * @title Search
 * @notice Раз на 60 сек видає гравцю 3 випадкових ресурси (ERC1155).
 * @dev Має роль MINTER у ResourceNFT1155. Псевдовипадковість: prevrandao/keccak.
 */
contract Search {
    ResourceNFT1155 public immutable resources;
    uint256 public constant COOLDOWN = 60;

    mapping(address => uint256) public lastSearchAt;

    constructor(address resources_) {
        resources = ResourceNFT1155(resources_);
    }

    function search() external {
        require(block.timestamp >= lastSearchAt[msg.sender] + COOLDOWN, "Search: cooldown");

        uint256[] memory ids = new uint256[](3);
        uint256[] memory amounts = new uint256[](3);

        for (uint256 i = 0; i < 3; i++) {
            uint256 seed = uint256(
                keccak256(
                    abi.encodePacked(block.prevrandao, block.timestamp, msg.sender, i, address(this))
                )
            );
            ids[i] = seed % 6; // 0..5
            amounts[i] = 1;
        }

        lastSearchAt[msg.sender] = block.timestamp;
        resources.mintBatchTo(msg.sender, ids, amounts);
    }
}
