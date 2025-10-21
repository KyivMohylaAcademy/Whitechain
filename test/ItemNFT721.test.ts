import { expect } from "chai";
import { ethers } from "hardhat";
import { ItemNFT721 } from "../typechain-types";
import { SignerWithAddress } from "@nomicfoundation/hardhat-ethers/signers";

describe("ItemNFT721", function () {
  let itemNFT: ItemNFT721;
  let owner: SignerWithAddress;
  let minter: SignerWithAddress;
  let burner: SignerWithAddress;
  let player: SignerWithAddress;

  const MINTER_ROLE = ethers.keccak256(ethers.toUtf8Bytes("MINTER_ROLE"));
  const BURNER_ROLE = ethers.keccak256(ethers.toUtf8Bytes("BURNER_ROLE"));
  const DEFAULT_ADMIN_ROLE = ethers.ZeroHash;

  beforeEach(async function () {
    [owner, minter, burner, player] = await ethers.getSigners();

    const ItemNFT721Factory = await ethers.getContractFactory("ItemNFT721");
    itemNFT = await ItemNFT721Factory.deploy();
    await itemNFT.waitForDeployment();

    // Grant roles
    await itemNFT.grantRole(MINTER_ROLE, minter.address);
    await itemNFT.grantRole(BURNER_ROLE, burner.address);
  });


  describe("Minting", function () {
    it("Should mint items with MINTER_ROLE", async function () {
      await itemNFT.connect(minter).mint(player.address, 0);
      expect(await itemNFT.balanceOf(player.address)).to.equal(1);
      
      await itemNFT.connect(minter).mint(player.address, 1);
      expect(await itemNFT.balanceOf(player.address)).to.equal(2);
    });

    it("Should revert without MINTER_ROLE", async function () {
      await expect(
        itemNFT.connect(player).mint(player.address, 0)
      ).to.be.reverted;
    });
  });

  describe("Burning", function () {
    it("Should burn item with BURNER_ROLE", async function () {
      await itemNFT.connect(minter).mint(player.address, 0);
      await itemNFT.connect(burner).burn(0);
      
      expect(await itemNFT.balanceOf(player.address)).to.equal(0);
    });
  });

  describe("Metadata", function () {
    it("Should return tokenURI", async function () {
      await itemNFT.connect(minter).mint(player.address, 0);
      const uri = await itemNFT.tokenURI(0);
      expect(uri).to.include("cossack-saber.json");
    });

    it("Should support ERC721 interface", async function () {
      expect(await itemNFT.supportsInterface("0x80ac58cd")).to.be.true;
    });
  });


});
