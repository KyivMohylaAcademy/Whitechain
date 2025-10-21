import { expect } from "chai";
import { ethers } from "hardhat";
import { Marketplace, ItemNFT721, MagicToken } from "../typechain-types";
import { SignerWithAddress } from "@nomicfoundation/hardhat-ethers/signers";

describe("Marketplace", function () {
  let marketplace: Marketplace;
  let itemNFT: ItemNFT721;
  let magicToken: MagicToken;
  let owner: SignerWithAddress;
  let player: SignerWithAddress;

  const MINTER_ROLE = ethers.keccak256(ethers.toUtf8Bytes("MINTER_ROLE"));
  const BURNER_ROLE = ethers.keccak256(ethers.toUtf8Bytes("BURNER_ROLE"));

  beforeEach(async function () {
    [owner, player] = await ethers.getSigners();

    // Deploy ItemNFT721
    const ItemNFT721Factory = await ethers.getContractFactory("ItemNFT721");
    itemNFT = await ItemNFT721Factory.deploy();
    await itemNFT.waitForDeployment();

    // Deploy MagicToken
    const MagicTokenFactory = await ethers.getContractFactory("MagicToken");
    magicToken = await MagicTokenFactory.deploy();
    await magicToken.waitForDeployment();

    // Deploy Marketplace
    const MarketplaceFactory = await ethers.getContractFactory("Marketplace");
    marketplace = await MarketplaceFactory.deploy(
      await itemNFT.getAddress(),
      await magicToken.getAddress()
    );
    await marketplace.waitForDeployment();

    // Grant roles
    await itemNFT.grantRole(MINTER_ROLE, owner.address);
    await itemNFT.grantRole(BURNER_ROLE, await marketplace.getAddress());
    await magicToken.grantRole(MINTER_ROLE, await marketplace.getAddress());
  });

  describe("Deployment", function () {
    it("Should revert with zero address", async function () {
      const MarketplaceFactory = await ethers.getContractFactory("Marketplace");
      await expect(
        MarketplaceFactory.deploy(ethers.ZeroAddress, await magicToken.getAddress())
      ).to.be.revertedWith("Marketplace: invalid item NFT address");
    });
  });

  describe("Set Item Price", function () {
    it("Should allow owner to set item price", async function () {
      const newPrice = ethers.parseEther("200");
      await marketplace.connect(owner).setItemPrice(0, newPrice);
      
      expect(await marketplace.getItemPrice(0)).to.equal(newPrice);
    });

    it("Should revert if non-owner tries to set price", async function () {
      await expect(
        marketplace.connect(player).setItemPrice(0, ethers.parseEther("200"))
      ).to.be.reverted;
    });
  });

  describe("Sell Item", function () {
    beforeEach(async function () {
      // Mint a Cossack Saber to player
      await itemNFT.connect(owner).mint(player.address, 0);
      
      // Approve marketplace to burn the NFT
      await itemNFT.connect(player).approve(await marketplace.getAddress(), 0);
    });

    it("Should sell item, burn NFT, and mint MAGIC tokens", async function () {
      await marketplace.connect(player).sellItem(0);
      
      expect(await magicToken.balanceOf(player.address)).to.equal(ethers.parseEther("100"));
      expect(await itemNFT.balanceOf(player.address)).to.equal(0);
    });

  });
});
