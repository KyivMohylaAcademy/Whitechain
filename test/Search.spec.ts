import { expect } from "chai";
import { ethers } from "hardhat";
import { time } from "@nomicfoundation/hardhat-toolbox/network-helpers";
import { deployAll } from "./helpers";

describe("Search", function () {
  it("returns 3 resources and enforces 60s cooldown", async () => {
    const { search, resources, user } = await deployAll();

    await expect(search.connect(user).search()).to.not.be.reverted;

    const ids = [0,1,2,3,4,5];
    const bals1 = await resources.balanceOfBatch(Array(ids.length).fill(user.address), ids);
    const total1 = bals1.reduce((acc, v) => acc + BigInt(v.toString()), BigInt(0));
    expect(total1).to.equal(BigInt(3));

    await expect(search.connect(user).search()).to.be.revertedWith("Search: cooldown");

    await time.increase(60);
    await expect(search.connect(user).search()).to.not.be.reverted;

    const bals2 = await resources.balanceOfBatch(Array(ids.length).fill(user.address), ids);
    const total2 = bals2.reduce((acc, v) => acc + BigInt(v.toString()), BigInt(0));
    expect(total2).to.equal(BigInt(6));
  });
});
