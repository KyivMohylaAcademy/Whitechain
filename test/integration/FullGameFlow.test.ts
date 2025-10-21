import { expect } from "chai";
import { ethers } from "hardhat";
import { 
  Crafting, 
  ResourceNFT1155, 
  ItemNFT721, 
  MagicToken, 
  Marketplace 
} from "../../typechain-types";
import { SignerWithAddress } from "@nomicfoundation/hardhat-ethers/signers";
import { time } from "@nomicfoundation/hardhat-network-helpers";

describe("Full Game Flow Integration", function () {
  let crafting: Crafting;
  let resourceNFT: ResourceNFT1155;
  let itemNFT: ItemNFT721;
  let magicToken: MagicToken;
  let marketplace: Marketplace;
  let owner: SignerWithAddress;
  let player1: SignerWithAddress;
  let player2: SignerWithAddress;

  const MINTER_ROLE = ethers.keccak256(ethers.toUtf8Bytes("MINTER_ROLE"));
  const BURNER_ROLE = ethers.keccak256(ethers.toUtf8Bytes("BURNER_ROLE"));

  beforeEach(async function () {
    [owner, player1, player2] = await ethers.getSigners();

    // Deploy all contracts
    const ResourceNFT1155Factory = await ethers.getContractFactory("ResourceNFT1155");
    resourceNFT = await ResourceNFT1155Factory.deploy("https://game.example/metadata/");
    await resourceNFT.waitForDeployment();

    const ItemNFT721Factory = await ethers.getContractFactory("ItemNFT721");
    itemNFT = await ItemNFT721Factory.deploy();
    await itemNFT.waitForDeployment();

    const MagicTokenFactory = await ethers.getContractFactory("MagicToken");
    magicToken = await MagicTokenFactory.deploy();
    await magicToken.waitForDeployment();

    const CraftingFactory = await ethers.getContractFactory("Crafting");
    crafting = await CraftingFactory.deploy(
      await resourceNFT.getAddress(),
      await itemNFT.getAddress()
    );
    await crafting.waitForDeployment();

    const MarketplaceFactory = await ethers.getContractFactory("Marketplace");
    marketplace = await MarketplaceFactory.deploy(
      await itemNFT.getAddress(),
      await magicToken.getAddress()
    );
    await marketplace.waitForDeployment();

    // Setup roles
    await resourceNFT.grantRole(MINTER_ROLE, await crafting.getAddress());
    await resourceNFT.grantRole(BURNER_ROLE, await crafting.getAddress());
    await itemNFT.grantRole(MINTER_ROLE, await crafting.getAddress());
    await itemNFT.grantRole(BURNER_ROLE, await marketplace.getAddress());
    await magicToken.grantRole(MINTER_ROLE, await marketplace.getAddress());
  });

  describe("Complete Game Cycle", function () {
    it("Should complete full game flow: search → craft → sell", async function () {
      // Step 1: Player searches for resources multiple times
      await crafting.connect(player1).searchResources();
      await time.increase(60);
      await crafting.connect(player1).searchResources();
      await time.increase(60);
      await crafting.connect(player1).searchResources();

      // Check player has resources
      let totalResources = 0;
      for (let i = 0; i < 6; i++) {
        const balance = await resourceNFT.balanceOf(player1.address, i);
        totalResources += Number(balance);
      }
      expect(totalResources).to.be.greaterThan(0);

      // Step 2: Manually give player exact resources for crafting
      await resourceNFT.grantRole(MINTER_ROLE, owner.address);
      await resourceNFT.mint(player1.address, 1, 3); // 3× Iron
      await resourceNFT.mint(player1.address, 0, 1); // 1× Wood
      await resourceNFT.mint(player1.address, 3, 1); // 1× Leather

      // Step 3: Craft Cossack Saber
      await crafting.connect(player1).craftCossackSaber();
      expect(await itemNFT.balanceOf(player1.address)).to.equal(1);

      // Step 4: Approve marketplace and sell item
      await itemNFT.connect(player1).approve(await marketplace.getAddress(), 0);
      await marketplace.connect(player1).sellItem(0);

      // Verify player received tokens
      const expectedPrice = ethers.parseEther("100");
      expect(await magicToken.balanceOf(player1.address)).to.equal(expectedPrice);

      // Verify item was burned
      expect(await itemNFT.balanceOf(player1.address)).to.equal(0);
    });

    it("Should allow multiple players to play simultaneously", async function () {
      // Both players search for resources
      await crafting.connect(player1).searchResources();
      await crafting.connect(player2).searchResources();

      // Grant resources for crafting different items
      await resourceNFT.grantRole(MINTER_ROLE, owner.address);
      
      // Player1: Cossack Saber
      await resourceNFT.mint(player1.address, 1, 3);
      await resourceNFT.mint(player1.address, 0, 1);
      await resourceNFT.mint(player1.address, 3, 1);
      
      // Player2: Elder Staff
      await resourceNFT.mint(player2.address, 0, 2);
      await resourceNFT.mint(player2.address, 2, 1);
      await resourceNFT.mint(player2.address, 5, 1);

      // Both craft items
      await crafting.connect(player1).craftCossackSaber();
      await crafting.connect(player2).craftElderStaff();

      expect(await itemNFT.balanceOf(player1.address)).to.equal(1);
      expect(await itemNFT.balanceOf(player2.address)).to.equal(1);

      // Both sell items
      await itemNFT.connect(player1).approve(await marketplace.getAddress(), 0);
      await itemNFT.connect(player2).approve(await marketplace.getAddress(), 1);
      
      await marketplace.connect(player1).sellItem(0);
      await marketplace.connect(player2).sellItem(1);

      // Verify different prices
      expect(await magicToken.balanceOf(player1.address)).to.equal(ethers.parseEther("100"));
      expect(await magicToken.balanceOf(player2.address)).to.equal(ethers.parseEther("150"));
    });

    it("Should enforce all game rules and restrictions", async function () {
      // Cannot craft without resources
      await expect(
        crafting.connect(player1).craftCossackSaber()
      ).to.be.reverted;

      // Cannot search during cooldown
      await crafting.connect(player1).searchResources();
      await expect(
        crafting.connect(player1).searchResources()
      ).to.be.revertedWith("Crafting: search on cooldown");

      // Cannot sell item without ownership
      await resourceNFT.grantRole(MINTER_ROLE, owner.address);
      await resourceNFT.mint(player1.address, 1, 3);
      await resourceNFT.mint(player1.address, 0, 1);
      await resourceNFT.mint(player1.address, 3, 1);
      await crafting.connect(player1).craftCossackSaber();

      await expect(
        marketplace.connect(player2).sellItem(0)
      ).to.be.revertedWith("Marketplace: caller is not the owner");

      // Cannot mint tokens directly
      await expect(
        magicToken.connect(player1).mint(player1.address, ethers.parseEther("1000"))
      ).to.be.reverted;

      // Cannot mint resources directly
      await expect(
        resourceNFT.connect(player1).mint(player1.address, 0, 100)
      ).to.be.reverted;

      // Cannot mint items directly
      await expect(
        itemNFT.connect(player1).mint(player1.address, 0)
      ).to.be.reverted;
    });

    it("Should handle complex crafting scenarios", async function () {
      await resourceNFT.grantRole(MINTER_ROLE, owner.address);

      // Give player enough resources for both items
      await resourceNFT.mint(player1.address, 1, 7); // 7× Iron (3+4)
      await resourceNFT.mint(player1.address, 0, 3); // 3× Wood (1+2)
      await resourceNFT.mint(player1.address, 3, 1); // 1× Leather
      await resourceNFT.mint(player1.address, 2, 1); // 1× Gold
      await resourceNFT.mint(player1.address, 5, 1); // 1× Diamond

      // Craft both items
      await crafting.connect(player1).craftCossackSaber();
      await crafting.connect(player1).craftElderStaff();

      // Verify both items created
      expect(await itemNFT.balanceOf(player1.address)).to.equal(2);

      // Sell both items
      await itemNFT.connect(player1).approve(await marketplace.getAddress(), 0);
      await itemNFT.connect(player1).approve(await marketplace.getAddress(), 1);
      
      await marketplace.connect(player1).sellItem(0);
      await marketplace.connect(player1).sellItem(1);

      // Total earnings: 100 + 150 = 250 MAGIC
      expect(await magicToken.balanceOf(player1.address)).to.equal(ethers.parseEther("250"));
    });

    it("Should allow item transfers between players", async function () {
      // Player1 crafts an item
      await resourceNFT.grantRole(MINTER_ROLE, owner.address);
      await resourceNFT.mint(player1.address, 1, 3);
      await resourceNFT.mint(player1.address, 0, 1);
      await resourceNFT.mint(player1.address, 3, 1);
      await crafting.connect(player1).craftCossackSaber();

      // Transfer to player2
      await itemNFT.connect(player1).transferFrom(player1.address, player2.address, 0);
      
      expect(await itemNFT.ownerOf(0)).to.equal(player2.address);

      // Player2 sells the item
      await itemNFT.connect(player2).approve(await marketplace.getAddress(), 0);
      await marketplace.connect(player2).sellItem(0);

      // Player2 receives tokens
      expect(await magicToken.balanceOf(player2.address)).to.equal(ethers.parseEther("100"));
      expect(await magicToken.balanceOf(player1.address)).to.equal(0);
    });

    it("Should track total supply correctly", async function () {
      // Initial supplies
      expect(await magicToken.totalSupply()).to.equal(0);
      expect(await itemNFT.totalSupply()).to.equal(0);

      // Craft items
      await resourceNFT.grantRole(MINTER_ROLE, owner.address);
      await resourceNFT.mint(player1.address, 1, 3);
      await resourceNFT.mint(player1.address, 0, 1);
      await resourceNFT.mint(player1.address, 3, 1);
      await crafting.connect(player1).craftCossackSaber();

      expect(await itemNFT.totalSupply()).to.equal(1);

      // Sell item
      await itemNFT.connect(player1).approve(await marketplace.getAddress(), 0);
      await marketplace.connect(player1).sellItem(0);

      // Token supply increases, NFT supply stays the same (counter doesn't decrease)
      expect(await magicToken.totalSupply()).to.equal(ethers.parseEther("100"));
      expect(await itemNFT.totalSupply()).to.equal(1); // Counter doesn't decrease on burn
    });
  });

  describe("Game Economics", function () {
    it("Should maintain correct token economics", async function () {
      await resourceNFT.grantRole(MINTER_ROLE, owner.address);

      // Simulate 10 Cossack Saber sales
      for (let i = 0; i < 10; i++) {
        await resourceNFT.mint(player1.address, 1, 3);
        await resourceNFT.mint(player1.address, 0, 1);
        await resourceNFT.mint(player1.address, 3, 1);
        await crafting.connect(player1).craftCossackSaber();
        await itemNFT.connect(player1).approve(await marketplace.getAddress(), i);
        await marketplace.connect(player1).sellItem(i);
      }

      // Total: 10 × 100 = 1000 MAGIC
      expect(await magicToken.balanceOf(player1.address)).to.equal(ethers.parseEther("1000"));
    });

    it("Should allow price adjustments by owner", async function () {
      // Change prices
      await marketplace.connect(owner).setItemPrice(0, ethers.parseEther("500"));
      await marketplace.connect(owner).setItemPrice(1, ethers.parseEther("750"));

      // Craft and sell with new prices
      await resourceNFT.grantRole(MINTER_ROLE, owner.address);
      await resourceNFT.mint(player1.address, 1, 3);
      await resourceNFT.mint(player1.address, 0, 1);
      await resourceNFT.mint(player1.address, 3, 1);
      await crafting.connect(player1).craftCossackSaber();

      await itemNFT.connect(player1).approve(await marketplace.getAddress(), 0);
      await marketplace.connect(player1).sellItem(0);

      expect(await magicToken.balanceOf(player1.address)).to.equal(ethers.parseEther("500"));
    });
  });
});
