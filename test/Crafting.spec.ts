import { expect } from "chai";
import { deployAll } from "./helpers";
import { ethers } from "hardhat";

describe("Crafting", function () {
  it("craftSabre burns resources and mints ERC721", async () => {
    const { resources, crafting, sabre, user } = await deployAll();

    await (await resources.grantRole(await resources.MINTER_ROLE(), user.address)).wait();
    await resources.connect(user).mintBatchTo(
      user.address,
      [1,0,3],      // IRON, WOOD, LEATHER (id: 1,0,3)
      [3,1,1]
    );

    const before = await resources.balanceOfBatch(
      [user.address,user.address,user.address],
      [1,0,3]
    );

    const tx = await crafting.connect(user).craftSabre();
    await tx.wait();

    const after = await resources.balanceOfBatch(
      [user.address,user.address,user.address],
      [1,0,3]
    );
    expect(BigInt(before[0]) - BigInt(after[0])).to.eq(BigInt(3));
    expect(BigInt(before[1]) - BigInt(after[1])).to.eq(BigInt(1));
    expect(BigInt(before[2]) - BigInt(after[2])).to.eq(BigInt(1));

    expect(await sabre.ownerOf(BigInt(1))).to.eq(user.address);
  });

  it("craftStaff burns resources and mints ERC721", async () => {
    const { resources, crafting, staff, user } = await deployAll();

    await (await resources.grantRole(await resources.MINTER_ROLE(), user.address)).wait();

    await resources.connect(user).mintBatchTo(
      user.address,
      [0,2,5],
      [2,1,1]
    );

    const before = await resources.balanceOfBatch(
      [user.address,user.address,user.address],
      [0,2,5]
    );

    const tx = await crafting.connect(user).craftStaff();
    await tx.wait();

    const after = await resources.balanceOfBatch(
      [user.address,user.address,user.address],
      [0,2,5]
    );
    expect(BigInt(before[0]) - BigInt(after[0])).to.eq(BigInt(2));
    expect(BigInt(before[1]) - BigInt(after[1])).to.eq(BigInt(1));
    expect(BigInt(before[2]) - BigInt(after[2])).to.eq(BigInt(1));

    expect(await staff.ownerOf(BigInt(1))).to.eq(user.address);
  });

  it("reverts when player lacks resources", async () => {
    const { crafting, user } = await deployAll();
    await expect(crafting.connect(user).craftSabre()).to.be.reverted; // burn має впасти
    await expect(crafting.connect(user).craftStaff()).to.be.reverted;
  });
});
