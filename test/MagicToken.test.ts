import { expect } from "chai";
import { ethers } from "hardhat";
import { MagicToken } from "../typechain-types";
import { SignerWithAddress } from "@nomicfoundation/hardhat-ethers/signers";

describe("MagicToken", function () {
  let magicToken: MagicToken;
  let owner: SignerWithAddress;
  let minter: SignerWithAddress;
  let player: SignerWithAddress;

  const MINTER_ROLE = ethers.keccak256(ethers.toUtf8Bytes("MINTER_ROLE"));
  const DEFAULT_ADMIN_ROLE = ethers.ZeroHash;

  beforeEach(async function () {
    [owner, minter, player] = await ethers.getSigners();

    const MagicTokenFactory = await ethers.getContractFactory("MagicToken");
    magicToken = await MagicTokenFactory.deploy();
    await magicToken.waitForDeployment();

    // Grant minter role
    await magicToken.grantRole(MINTER_ROLE, minter.address);
  });


  describe("Token Info", function () {
    it("Should have 18 decimals", async function () {
      expect(await magicToken.decimals()).to.equal(18);
    });

    it("Should support AccessControl interface", async function () {
      expect(await magicToken.supportsInterface("0x7965db0b")).to.be.true;
    });
  });

  describe("Minting", function () {
    it("Should mint tokens with MINTER_ROLE", async function () {
      const amount = ethers.parseEther("100");
      await magicToken.connect(minter).mint(player.address, amount);
      
      expect(await magicToken.balanceOf(player.address)).to.equal(amount);
    });

    it("Should revert without MINTER_ROLE", async function () {
      await expect(
        magicToken.connect(player).mint(player.address, ethers.parseEther("100"))
      ).to.be.reverted;
    });
  });


});
