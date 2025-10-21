import { run } from "hardhat";
import * as fs from "fs";
import * as path from "path";

async function main() {
  console.log("🔍 Starting contract verification on Whitechain Testnet...\n");

  // Load deployment data
  const deploymentPath = path.join(__dirname, "..", "deployments", "whitechain-testnet.json");
  
  if (!fs.existsSync(deploymentPath)) {
    console.error("❌ Deployment file not found. Please deploy contracts first.");
    process.exit(1);
  }

  const deploymentData = JSON.parse(fs.readFileSync(deploymentPath, "utf8"));
  const contracts = deploymentData.contracts;

  console.log("📋 Loaded deployment data from:", deploymentPath);
  console.log("Network:", deploymentData.network);
  console.log("Chain ID:", deploymentData.chainId);
  console.log();

  // Verify ResourceNFT1155
  try {
    console.log("1️⃣  Verifying ResourceNFT1155...");
    await run("verify:verify", {
      address: contracts.ResourceNFT1155,
      constructorArguments: ["https://whitechain-game.example/metadata/"],
    });
    console.log("✅ ResourceNFT1155 verified");
  } catch (error: any) {
    console.log("⚠️  ResourceNFT1155:", error.message);
  }

  // Verify ItemNFT721
  try {
    console.log("\n2️⃣  Verifying ItemNFT721...");
    await run("verify:verify", {
      address: contracts.ItemNFT721,
      constructorArguments: [],
    });
    console.log("✅ ItemNFT721 verified");
  } catch (error: any) {
    console.log("⚠️  ItemNFT721:", error.message);
  }

  // Verify MagicToken
  try {
    console.log("\n3️⃣  Verifying MagicToken...");
    await run("verify:verify", {
      address: contracts.MagicToken,
      constructorArguments: [],
    });
    console.log("✅ MagicToken verified");
  } catch (error: any) {
    console.log("⚠️  MagicToken:", error.message);
  }

  // Verify Crafting
  try {
    console.log("\n4️⃣  Verifying Crafting...");
    await run("verify:verify", {
      address: contracts.Crafting,
      constructorArguments: [contracts.ResourceNFT1155, contracts.ItemNFT721],
    });
    console.log("✅ Crafting verified");
  } catch (error: any) {
    console.log("⚠️  Crafting:", error.message);
  }

  // Verify Marketplace
  try {
    console.log("\n5️⃣  Verifying Marketplace...");
    await run("verify:verify", {
      address: contracts.Marketplace,
      constructorArguments: [contracts.ItemNFT721, contracts.MagicToken],
    });
    console.log("✅ Marketplace verified");
  } catch (error: any) {
    console.log("⚠️  Marketplace:", error.message);
  }

  console.log("\n🎉 Verification process completed!");
  console.log("Check contracts on Whitechain Explorer:");
  console.log("https://explorer.whitechain.io\n");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
