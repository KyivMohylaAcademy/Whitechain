import { ethers } from "hardhat";

export async function deployAll() {
  const [deployer, user, other] = await ethers.getSigners();

  // Contracts
  const Resource1155 = await ethers.getContractFactory("ResourceNFT1155");
  const resources = await Resource1155.deploy(deployer.address, "ipfs://meta/{id}.json");
  await resources.waitForDeployment();

  const Sabre721 = await ethers.getContractFactory("ItemSabre721");
  const sabre = await Sabre721.deploy(deployer.address);
  await sabre.waitForDeployment();

  const Staff721 = await ethers.getContractFactory("ItemStaff721");
  const staff = await Staff721.deploy(deployer.address);
  await staff.waitForDeployment();

  const Magic = await ethers.getContractFactory("MagicToken");
  const magic = await Magic.deploy(deployer.address);
  await magic.waitForDeployment();

  const Search = await ethers.getContractFactory("Search");
  const search = await Search.deploy(await resources.getAddress());
  await search.waitForDeployment();

  const Crafting = await ethers.getContractFactory("Crafting");
  const crafting = await Crafting.deploy(
    await resources.getAddress(),
    await sabre.getAddress(),
    await staff.getAddress()
  );
  await crafting.waitForDeployment();

  const Marketplace = await ethers.getContractFactory("Marketplace");
  const marketplace = await Marketplace.deploy(
    await magic.getAddress(),
    await sabre.getAddress(),
    await staff.getAddress(),
    ethers.parseUnits("1000", 18),
    ethers.parseUnits("2000", 18)
  );
  await marketplace.waitForDeployment();

  // Grant roles as in deploy script
  await (await resources.grantRole(await resources.MINTER_ROLE(), await search.getAddress())).wait();
  await (await resources.grantRole(await resources.BURNER_ROLE(), await crafting.getAddress())).wait();

  await (await sabre.grantRole(await sabre.MINTER_ROLE(), await crafting.getAddress())).wait();
  await (await sabre.grantRole(await sabre.BURNER_ROLE(), await marketplace.getAddress())).wait();

  await (await staff.grantRole(await staff.MINTER_ROLE(), await crafting.getAddress())).wait();
  await (await staff.grantRole(await staff.BURNER_ROLE(), await marketplace.getAddress())).wait();

  await (await magic.grantRole(await magic.MINTER_ROLE(), await marketplace.getAddress())).wait();

  return {
    deployer, user, other,
    resources, sabre, staff, magic,
    search, crafting, marketplace
  };
}
