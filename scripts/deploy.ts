import { ethers } from "hardhat";
import * as fs from "fs";
import * as path from "path";

async function main() {
  console.log("🚀 Starting deployment to Whitechain Testnet...\n");

  const [deployer] = await ethers.getSigners();
  console.log("📝 Deploying contracts with account:", deployer.address);
  console.log("💰 Account balance:", ethers.formatEther(await ethers.provider.getBalance(deployer.address)), "ETH\n");

  // Deploy ResourceNFT1155
  console.log("1️⃣  Deploying ResourceNFT1155...");
  const ResourceNFT1155Factory = await ethers.getContractFactory("ResourceNFT1155");
  const resourceNFT = await ResourceNFT1155Factory.deploy("https://whitechain-game.example/metadata/");
  await resourceNFT.waitForDeployment();
  const resourceNFTAddress = await resourceNFT.getAddress();
  console.log("✅ ResourceNFT1155 deployed to:", resourceNFTAddress);

  // Deploy ItemNFT721
  console.log("\n2️⃣  Deploying ItemNFT721...");
  const ItemNFT721Factory = await ethers.getContractFactory("ItemNFT721");
  const itemNFT = await ItemNFT721Factory.deploy();
  await itemNFT.waitForDeployment();
  const itemNFTAddress = await itemNFT.getAddress();
  console.log("✅ ItemNFT721 deployed to:", itemNFTAddress);

  // Deploy MagicToken
  console.log("\n3️⃣  Deploying MagicToken...");
  const MagicTokenFactory = await ethers.getContractFactory("MagicToken");
  const magicToken = await MagicTokenFactory.deploy();
  await magicToken.waitForDeployment();
  const magicTokenAddress = await magicToken.getAddress();
  console.log("✅ MagicToken deployed to:", magicTokenAddress);

  // Deploy Crafting
  console.log("\n4️⃣  Deploying Crafting...");
  const CraftingFactory = await ethers.getContractFactory("Crafting");
  const crafting = await CraftingFactory.deploy(resourceNFTAddress, itemNFTAddress);
  await crafting.waitForDeployment();
  const craftingAddress = await crafting.getAddress();
  console.log("✅ Crafting deployed to:", craftingAddress);

  // Deploy Marketplace
  console.log("\n5️⃣  Deploying Marketplace...");
  const MarketplaceFactory = await ethers.getContractFactory("Marketplace");
  const marketplace = await MarketplaceFactory.deploy(itemNFTAddress, magicTokenAddress);
  await marketplace.waitForDeployment();
  const marketplaceAddress = await marketplace.getAddress();
  console.log("✅ Marketplace deployed to:", marketplaceAddress);

  // Setup roles
  console.log("\n🔧 Setting up roles and permissions...");
  
  const MINTER_ROLE = ethers.keccak256(ethers.toUtf8Bytes("MINTER_ROLE"));
  const BURNER_ROLE = ethers.keccak256(ethers.toUtf8Bytes("BURNER_ROLE"));

  console.log("  → Granting MINTER_ROLE to Crafting on ResourceNFT1155");
  await resourceNFT.grantRole(MINTER_ROLE, craftingAddress);
  
  console.log("  → Granting BURNER_ROLE to Crafting on ResourceNFT1155");
  await resourceNFT.grantRole(BURNER_ROLE, craftingAddress);
  
  console.log("  → Granting MINTER_ROLE to Crafting on ItemNFT721");
  await itemNFT.grantRole(MINTER_ROLE, craftingAddress);
  
  console.log("  → Granting BURNER_ROLE to Marketplace on ItemNFT721");
  await itemNFT.grantRole(BURNER_ROLE, marketplaceAddress);
  
  console.log("  → Granting MINTER_ROLE to Marketplace on MagicToken");
  await magicToken.grantRole(MINTER_ROLE, marketplaceAddress);
  
  console.log("✅ All roles configured successfully!");

  // Save deployment addresses
  const deploymentData = {
    network: "whitechain-testnet",
    chainId: 2625,
    deployer: deployer.address,
    timestamp: new Date().toISOString(),
    contracts: {
      ResourceNFT1155: resourceNFTAddress,
      ItemNFT721: itemNFTAddress,
      MagicToken: magicTokenAddress,
      Crafting: craftingAddress,
      Marketplace: marketplaceAddress,
    },
  };

  const deploymentsDir = path.join(__dirname, "..", "deployments");
  if (!fs.existsSync(deploymentsDir)) {
    fs.mkdirSync(deploymentsDir);
  }

  const deploymentPath = path.join(deploymentsDir, "whitechain-testnet.json");
  fs.writeFileSync(deploymentPath, JSON.stringify(deploymentData, null, 2));

  console.log("\n📄 Deployment data saved to:", deploymentPath);

  // Print summary
  console.log("\n" + "=".repeat(60));
  console.log("✨ DEPLOYMENT SUMMARY");
  console.log("=".repeat(60));
  console.log("ResourceNFT1155:", resourceNFTAddress);
  console.log("ItemNFT721:    ", itemNFTAddress);
  console.log("MagicToken:    ", magicTokenAddress);
  console.log("Crafting:      ", craftingAddress);
  console.log("Marketplace:   ", marketplaceAddress);
  console.log("=".repeat(60));
  console.log("\n🎉 Deployment completed successfully!");
  console.log("\n📋 Next steps:");
  console.log("  1. Run: npm run verify");
  console.log("  2. Run: npm run craft-demo");
  console.log("  3. Update README with contract addresses\n");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
