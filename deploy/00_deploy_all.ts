import { ethers } from "hardhat";


async function main() {
  const [deployer] = await ethers.getSigners();
  console.log(`Deployer: ${deployer.address}`);

  // ResourceNFT1155(admin, uri)
  const Resource1155 = await ethers.getContractFactory("ResourceNFT1155");
  const resources = await Resource1155.deploy(
    deployer.address,
    "ipfs://__REPLACE_ME__/metadata/{id}.json"
  );
  await resources.waitForDeployment();
  console.log("ResourceNFT1155:", await resources.getAddress());

  // ItemSabre721(admin)
  const Sabre721 = await ethers.getContractFactory("ItemSabre721");
  const sabre = await Sabre721.deploy(deployer.address);
  await sabre.waitForDeployment();
  console.log("ItemSabre721:", await sabre.getAddress());

  // ItemStaff721(admin)
  const Staff721 = await ethers.getContractFactory("ItemStaff721");
  const staff = await Staff721.deploy(deployer.address);
  await staff.waitForDeployment();
  console.log("ItemStaff721:", await staff.getAddress());

  // MagicToken(admin)
  const Magic = await ethers.getContractFactory("MagicToken");
  const magic = await Magic.deploy(deployer.address);
  await magic.waitForDeployment();
  console.log("MagicToken:", await magic.getAddress());

  // Search(resources)
  const Search = await ethers.getContractFactory("Search");
  const search = await Search.deploy(await resources.getAddress());
  await search.waitForDeployment();
  console.log("Search:", await search.getAddress());

  // Crafting(resources, sabre, staff)
  const Crafting = await ethers.getContractFactory("Crafting");
  const crafting = await Crafting.deploy(
    await resources.getAddress(),
    await sabre.getAddress(),
    await staff.getAddress()
  );
  await crafting.waitForDeployment();
  console.log("Crafting:", await crafting.getAddress());

  // Marketplace(magic, sabre, staff, sabrePrice, staffPrice)
  const sabrePrice = ethers.parseUnits("1000", 18); 
  const staffPrice = ethers.parseUnits("2000", 18); 
  const Marketplace = await ethers.getContractFactory("Marketplace");
  const marketplace = await Marketplace.deploy(
    await magic.getAddress(),
    await sabre.getAddress(),
    await staff.getAddress(),
    sabrePrice,
    staffPrice
  );
  await marketplace.waitForDeployment();
  console.log("Marketplace:", await marketplace.getAddress());

  // Resource1155: MINTER -> Search, BURNER -> Crafting
  const RES_MINTER = await resources.MINTER_ROLE();
  const RES_BURNER = await resources.BURNER_ROLE();
  await (await resources.grantRole(RES_MINTER, await search.getAddress())).wait();
  await (await resources.grantRole(RES_BURNER, await crafting.getAddress())).wait();
  console.log("Resource roles granted: MINTER->Search, BURNER->Crafting");

  // Sabre721: MINTER -> Crafting, BURNER -> Marketplace
  const SABRE_MINTER = await sabre.MINTER_ROLE();
  const SABRE_BURNER = await sabre.BURNER_ROLE();
  await (await sabre.grantRole(SABRE_MINTER, await crafting.getAddress())).wait();
  await (await sabre.grantRole(SABRE_BURNER, await marketplace.getAddress())).wait();
  console.log("Sabre roles granted: MINTER->Crafting, BURNER->Marketplace");

  // Staff721: MINTER -> Crafting, BURNER -> Marketplace
  const STAFF_MINTER = await staff.MINTER_ROLE();
  const STAFF_BURNER = await staff.BURNER_ROLE();
  await (await staff.grantRole(STAFF_MINTER, await crafting.getAddress())).wait();
  await (await staff.grantRole(STAFF_BURNER, await marketplace.getAddress())).wait();
  console.log("Staff roles granted: MINTER->Crafting, BURNER->Marketplace");

  // MagicToken: MINTER -> Marketplace
  const MAGIC_MINTER = await magic.MINTER_ROLE();
  await (await magic.grantRole(MAGIC_MINTER, await marketplace.getAddress())).wait();
  console.log("Magic MINTER role granted -> Marketplace");

  console.log("\n=== DEPLOYED ADDRESSES ===");
  console.log("ResourceNFT1155:", await resources.getAddress());
  console.log("ItemSabre721    :", await sabre.getAddress());
  console.log("ItemStaff721    :", await staff.getAddress());
  console.log("MagicToken      :", await magic.getAddress());
  console.log("Search          :", await search.getAddress());
  console.log("Crafting        :", await crafting.getAddress());
  console.log("Marketplace     :", await marketplace.getAddress());
  console.log("==========================");
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
