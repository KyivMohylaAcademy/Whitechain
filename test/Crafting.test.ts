import { expect } from "chai";
import { ethers } from "hardhat";
import { Crafting, ResourceNFT1155, ItemNFT721 } from "../typechain-types";
import { SignerWithAddress } from "@nomicfoundation/hardhat-ethers/signers";
import { time } from "@nomicfoundation/hardhat-network-helpers";

describe("Crafting", function () {
  let crafting: Crafting;
  let resourceNFT: ResourceNFT1155;
  let itemNFT: ItemNFT721;
  let owner: SignerWithAddress;
  let player: SignerWithAddress;

  const MINTER_ROLE = ethers.keccak256(ethers.toUtf8Bytes("MINTER_ROLE"));
  const BURNER_ROLE = ethers.keccak256(ethers.toUtf8Bytes("BURNER_ROLE"));

  beforeEach(async function () {
    [owner, player] = await ethers.getSigners();

    // Deploy ResourceNFT1155
    const ResourceNFT1155Factory = await ethers.getContractFactory("ResourceNFT1155");
    resourceNFT = await ResourceNFT1155Factory.deploy("https://game.example/metadata/");
    await resourceNFT.waitForDeployment();

    // Deploy ItemNFT721
    const ItemNFT721Factory = await ethers.getContractFactory("ItemNFT721");
    itemNFT = await ItemNFT721Factory.deploy();
    await itemNFT.waitForDeployment();

    // Deploy Crafting
    const CraftingFactory = await ethers.getContractFactory("Crafting");
    crafting = await CraftingFactory.deploy(
      await resourceNFT.getAddress(),
      await itemNFT.getAddress()
    );
    await crafting.waitForDeployment();

    // Grant roles
    await resourceNFT.grantRole(MINTER_ROLE, await crafting.getAddress());
    await resourceNFT.grantRole(BURNER_ROLE, await crafting.getAddress());
    await itemNFT.grantRole(MINTER_ROLE, await crafting.getAddress());
  });

  describe("Deployment", function () {
    it("Should revert with zero address inputs", async function () {
      const CraftingFactory = await ethers.getContractFactory("Crafting");
      await expect(
        CraftingFactory.deploy(ethers.ZeroAddress, await itemNFT.getAddress())
      ).to.be.revertedWith("Crafting: invalid resource NFT address");
      
      await expect(
        CraftingFactory.deploy(await resourceNFT.getAddress(), ethers.ZeroAddress)
      ).to.be.revertedWith("Crafting: invalid item NFT address");
    });
  });

  describe("Search Resources", function () {
    it("Should allow player to search for resources", async function () {
      await crafting.connect(player).searchResources();
      
      // Check that player received 3 resources
      let totalResources = 0;
      for (let i = 0; i < 6; i++) {
        const balance = await resourceNFT.balanceOf(player.address, i);
        totalResources += Number(balance);
      }
      expect(totalResources).to.equal(3);
    });

    it("Should enforce 60 second cooldown", async function () {
      await crafting.connect(player).searchResources();

      await expect(
        crafting.connect(player).searchResources()
      ).to.be.revertedWith("Crafting: search on cooldown");
      
      // Fast forward time by 60 seconds
      await time.increase(60);
      await expect(crafting.connect(player).searchResources()).to.not.be.reverted;
    });

    it("Should return next search time", async function () {
      expect(await crafting.getNextSearchTime(player.address)).to.equal(0);
      
      const tx = await crafting.connect(player).searchResources();
      const receipt = await tx.wait();
      const block = await ethers.provider.getBlock(receipt!.blockNumber);
      
      expect(await crafting.getNextSearchTime(player.address)).to.equal(block!.timestamp + 60);
    });
  });

  describe("Craft Cossack Saber", function () {
    beforeEach(async function () {
      // Mint required resources: 3× Iron, 1× Wood, 1× Leather
      await resourceNFT.grantRole(MINTER_ROLE, owner.address);
      await resourceNFT.grantRole(BURNER_ROLE, owner.address);
      await resourceNFT.mint(player.address, 1, 3); // Iron
      await resourceNFT.mint(player.address, 0, 1); // Wood
      await resourceNFT.mint(player.address, 3, 1); // Leather
    });

    it("Should craft Cossack Saber and burn resources", async function () {
      await crafting.connect(player).craftCossackSaber();
      
      expect(await itemNFT.balanceOf(player.address)).to.equal(1);
      expect(await itemNFT.ownerOf(0)).to.equal(player.address);
      
      // Verify resources burned
      expect(await resourceNFT.balanceOf(player.address, 1)).to.equal(0); // Iron
      expect(await resourceNFT.balanceOf(player.address, 0)).to.equal(0); // Wood
      expect(await resourceNFT.balanceOf(player.address, 3)).to.equal(0); // Leather
    });
  });

});
