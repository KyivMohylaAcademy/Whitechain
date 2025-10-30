import { expect } from "chai";
import { ethers } from "hardhat";
import { deployAll } from "./helpers";

describe("Tokens (roles & guards)", function () {
  it("ResourceNFT1155: only MINTER can mint, only BURNER can burn", async () => {
    const { resources, user, deployer } = await deployAll();

    await expect(resources.connect(user).mintTo(user.address, 0, 1)).to.be.reverted;

    await (await resources.grantRole(await resources.MINTER_ROLE(), user.address)).wait();
    await expect(resources.connect(user).mintTo(user.address, 0, 2)).to.not.be.reverted;

    await expect(resources.connect(user).burnFrom(user.address, 0, 1)).to.be.reverted;

    await (await resources.grantRole(await resources.BURNER_ROLE(), user.address)).wait();
    await expect(resources.connect(user).burnFrom(user.address, 0, 1)).to.not.be.reverted;

    expect(await resources.hasRole(await resources.DEFAULT_ADMIN_ROLE(), deployer.address)).to.eq(true);
  });

it("Item721: only MINTER can mint, only BURNER can burn (Sabre & Staff)", async () => {
  const { sabre, staff, deployer, user } = await deployAll();

  await expect(sabre.connect(user).mintTo(user.address)).to.be.reverted;
  await expect(staff.connect(user).mintTo(user.address)).to.be.reverted;

  await (await sabre.grantRole(await sabre.MINTER_ROLE(), user.address)).wait();
  await (await staff.grantRole(await staff.MINTER_ROLE(), user.address)).wait();

  const txSabre = await sabre.connect(user).mintTo(user.address);
  await txSabre.wait();
  const sabreId = BigInt(1); 

  const txStaff = await staff.connect(user).mintTo(user.address);
  await txStaff.wait();
  const staffId = BigInt(1);

  await expect(sabre.connect(user).burn(sabreId)).to.be.reverted;
  await expect(staff.connect(user).burn(staffId)).to.be.reverted;

  await (await sabre.grantRole(await sabre.BURNER_ROLE(), deployer.address)).wait();
  await (await staff.grantRole(await staff.BURNER_ROLE(), deployer.address)).wait();

  await expect(sabre.connect(deployer).burn(sabreId)).to.not.be.reverted;
  await expect(staff.connect(deployer).burn(staffId)).to.not.be.reverted;
});


  it("MagicToken: only MINTER can mint", async () => {
    const { magic, user } = await deployAll();

    await expect(magic.connect(user).mint(user.address, 1)).to.be.reverted;

    await (await magic.grantRole(await magic.MINTER_ROLE(), user.address)).wait();
    await expect(magic.connect(user).mint(user.address, 123)).to.not.be.reverted;

    expect(await magic.balanceOf(user.address)).to.equal(BigInt(123));
  });
});
