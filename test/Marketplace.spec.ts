import { expect } from "chai";
import { deployAll } from "./helpers";
import { ethers } from "hardhat";

describe("Marketplace", function () {
  it("sellSabre burns NFT and mints MAGIC to seller", async () => {
    const { resources, crafting, sabre, marketplace, magic, user } = await deployAll();

    await (await resources.grantRole(await resources.MINTER_ROLE(), user.address)).wait();
    await resources.connect(user).mintBatchTo(user.address, [1,0,3], [3,1,1]); // IRON, WOOD, LEATHER

    await (await crafting.connect(user).craftSabre()).wait();
    expect(await sabre.ownerOf(1)).to.eq(user.address);

    const balBefore = await magic.balanceOf(user.address);

    await expect(marketplace.connect(user).sellSabre(1)).to.not.be.reverted;

    await expect(sabre.ownerOf(1)).to.be.reverted; 
    const balAfter = await magic.balanceOf(user.address);
    expect(balAfter - balBefore).to.eq(ethers.parseUnits("1000", 18));
  });

  it("sellStaff burns NFT and mints MAGIC to seller", async () => {
    const { resources, crafting, staff, marketplace, magic, user } = await deployAll();

    await (await resources.grantRole(await resources.MINTER_ROLE(), user.address)).wait();
    await resources.connect(user).mintBatchTo(user.address, [0,2,5], [2,1,1]); // WOOD,GOLD,DIAMOND

    await (await crafting.connect(user).craftStaff()).wait();
    expect(await staff.ownerOf(1)).to.eq(user.address);

    const balBefore = await magic.balanceOf(user.address);

    await expect(marketplace.connect(user).sellStaff(1)).to.not.be.reverted;

    await expect(staff.ownerOf(1)).to.be.reverted;
    const balAfter = await magic.balanceOf(user.address);
    expect(balAfter - balBefore).to.eq(ethers.parseUnits("2000", 18));
  });

  it("only admin can setPrices", async () => {
    const { marketplace, user } = await deployAll();
    await expect(marketplace.connect(user).setPrices(1, 1)).to.be.revertedWith("Only admin");
    await expect(marketplace.setPrices(123, 456)).to.not.be.reverted;
  });

  it("seller must own the token", async () => {
    const { sabre, marketplace, deployer, user } = await deployAll();

    await (await sabre.grantRole(await sabre.MINTER_ROLE(), deployer.address)).wait();
    await (await sabre.mintTo(deployer.address)).wait();

    await expect(marketplace.connect(user).sellSabre(1)).to.be.revertedWith("Not token owner");
  });
});
