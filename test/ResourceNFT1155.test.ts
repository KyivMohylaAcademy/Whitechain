import { expect } from "chai";
import { ethers } from "hardhat";
import { ResourceNFT1155 } from "../typechain-types";
import { SignerWithAddress } from "@nomicfoundation/hardhat-ethers/signers";

describe("ResourceNFT1155", function () {
  let resourceNFT: ResourceNFT1155;
  let owner: SignerWithAddress;
  let minter: SignerWithAddress;
  let burner: SignerWithAddress;
  let player: SignerWithAddress;

  const MINTER_ROLE = ethers.keccak256(ethers.toUtf8Bytes("MINTER_ROLE"));
  const BURNER_ROLE = ethers.keccak256(ethers.toUtf8Bytes("BURNER_ROLE"));
  const DEFAULT_ADMIN_ROLE = ethers.ZeroHash;

  beforeEach(async function () {
    [owner, minter, burner, player] = await ethers.getSigners();

    const ResourceNFT1155Factory = await ethers.getContractFactory("ResourceNFT1155");
    resourceNFT = await ResourceNFT1155Factory.deploy("https://game.example/metadata/");
    await resourceNFT.waitForDeployment();

    // Grant roles
    await resourceNFT.grantRole(MINTER_ROLE, minter.address);
    await resourceNFT.grantRole(BURNER_ROLE, burner.address);
  });


  describe("Minting", function () {
    it("Should mint resources with MINTER_ROLE", async function () {
      await resourceNFT.connect(minter).mint(player.address, 0, 5);
      expect(await resourceNFT.balanceOf(player.address, 0)).to.equal(5);
    });

    it("Should revert without MINTER_ROLE", async function () {
      await expect(
        resourceNFT.connect(player).mint(player.address, 0, 5)
      ).to.be.reverted;
    });
  });

  describe("Burning", function () {
    beforeEach(async function () {
      await resourceNFT.connect(minter).mint(player.address, 0, 10);
    });

    it("Should burn resources with BURNER_ROLE", async function () {
      await resourceNFT.connect(burner).burn(player.address, 0, 5);
      expect(await resourceNFT.balanceOf(player.address, 0)).to.equal(5);
    });
  });

  describe("Metadata", function () {
    it("Should return correct URI for resource types", async function () {
      const uri = await resourceNFT.uri(0);
      expect(uri).to.include("wood.json");
    });

    it("Should support ERC1155 interface", async function () {
      expect(await resourceNFT.supportsInterface("0xd9b67a26")).to.be.true;
    });
  });
});
