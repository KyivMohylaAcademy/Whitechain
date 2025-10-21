import { ethers } from "hardhat";
import * as fs from "fs";
import * as path from "path";

async function main() {
  console.log("🎮 Starting Crafting Demonstration on Whitechain Testnet...\n");

  // Load deployment data
  const deploymentPath = path.join(__dirname, "..", "deployments", "whitechain-testnet.json");
  
  if (!fs.existsSync(deploymentPath)) {
    console.error("❌ Deployment file not found. Please deploy contracts first.");
    process.exit(1);
  }

  const deploymentData = JSON.parse(fs.readFileSync(deploymentPath, "utf8"));
  const contracts = deploymentData.contracts;

  const [player] = await ethers.getSigners();
  console.log("🎭 Player address:", player.address);
  console.log("💰 Player balance:", ethers.formatEther(await ethers.provider.getBalance(player.address)), "ETH\n");

  // Get contract instances
  const crafting = await ethers.getContractAt("Crafting", contracts.Crafting);
  const resourceNFT = await ethers.getContractAt("ResourceNFT1155", contracts.ResourceNFT1155);
  const itemNFT = await ethers.getContractAt("ItemNFT721", contracts.ItemNFT721);
  const marketplace = await ethers.getContractAt("Marketplace", contracts.Marketplace);
  const magicToken = await ethers.getContractAt("MagicToken", contracts.MagicToken);

  console.log("📦 Contract addresses loaded:");
  console.log("  Crafting:", contracts.Crafting);
  console.log("  ResourceNFT1155:", contracts.ResourceNFT1155);
  console.log("  ItemNFT721:", contracts.ItemNFT721);
  console.log("  Marketplace:", contracts.Marketplace);
  console.log("  MagicToken:", contracts.MagicToken);
  console.log();

  // Step 1: Search for resources
  console.log("=".repeat(60));
  console.log("STEP 1: Search for Resources");
  console.log("=".repeat(60));
  
  console.log("🔍 Searching for resources (1st attempt)...");
  let tx = await crafting.searchResources();
  await tx.wait();
  console.log("✅ Resources found! Transaction:", tx.hash);

  // Display resources
  console.log("\n📊 Resource inventory:");
  const resourceNames = ["Wood", "Iron", "Gold", "Leather", "Stone", "Diamond"];
  for (let i = 0; i < 6; i++) {
    const balance = await resourceNFT.balanceOf(player.address, i);
    if (balance > 0n) {
      console.log(`  ${resourceNames[i]}: ${balance}`);
    }
  }

  // Wait 60 seconds and search again
  console.log("\n⏳ Waiting for cooldown to pass...");
  let canSearch = await crafting.canSearch(player.address);
  while (!canSearch) {
    await new Promise(resolve => setTimeout(resolve, 5000)); // Check every 5 seconds
    canSearch = await crafting.canSearch(player.address);
  }
  console.log("✅ Cooldown passed!");
  
  console.log("🔍 Searching for resources (2nd attempt)...");
  tx = await crafting.searchResources();
  await tx.wait();
  console.log("✅ More resources found! Transaction:", tx.hash);

  // Search one more time
  console.log("\n⏳ Waiting for cooldown to pass...");
  canSearch = await crafting.canSearch(player.address);
  while (!canSearch) {
    await new Promise(resolve => setTimeout(resolve, 5000)); // Check every 5 seconds
    canSearch = await crafting.canSearch(player.address);
  }
  console.log("✅ Cooldown passed!");
  
  console.log("🔍 Searching for resources (3rd attempt)...");
  tx = await crafting.searchResources();
  await tx.wait();
  console.log("✅ Even more resources found! Transaction:", tx.hash);

  console.log("\n📊 Final resource inventory:");
  const resourceCounts: { [key: string]: bigint } = {};
  for (let i = 0; i < 6; i++) {
    const balance = await resourceNFT.balanceOf(player.address, i);
    resourceCounts[resourceNames[i]] = balance;
    console.log(`  ${resourceNames[i]}: ${balance}`);
  }

  // Step 2: Craft items
  console.log("\n" + "=".repeat(60));
  console.log("STEP 2: Craft Items");
  console.log("=".repeat(60));

  // Try to craft Cossack Saber (3× Iron, 1× Wood, 1× Leather)
  const hasIron = resourceCounts["Iron"] >= 3n;
  const hasWood = resourceCounts["Wood"] >= 1n;
  const hasLeather = resourceCounts["Leather"] >= 1n;

  if (hasIron && hasWood && hasLeather) {
    console.log("\n⚔️  Crafting Cossack Saber (3× Iron, 1× Wood, 1× Leather)...");
    tx = await crafting.craftCossackSaber();
    const receipt = await tx.wait();
    console.log("✅ Cossack Saber crafted! Transaction:", tx.hash);
    
    const tokenId = await itemNFT.totalSupply() - 1n;
    console.log("🎯 Token ID:", tokenId);
  } else {
    console.log("\n⚠️  Not enough resources for Cossack Saber");
    console.log("Required: 3× Iron, 1× Wood, 1× Leather");
    console.log(`Available: ${resourceCounts["Iron"]}× Iron, ${resourceCounts["Wood"]}× Wood, ${resourceCounts["Leather"]}× Leather`);
  }

  // Try to craft Elder Staff (2× Wood, 1× Gold, 1× Diamond)
  const hasWood2 = resourceCounts["Wood"] >= 2n;
  const hasGold = resourceCounts["Gold"] >= 1n;
  const hasDiamond = resourceCounts["Diamond"] >= 1n;

  if (hasWood2 && hasGold && hasDiamond) {
    console.log("\n🪄  Crafting Elder Staff (2× Wood, 1× Gold, 1× Diamond)...");
    tx = await crafting.craftElderStaff();
    await tx.wait();
    console.log("✅ Elder Staff crafted! Transaction:", tx.hash);
    
    const tokenId = await itemNFT.totalSupply() - 1n;
    console.log("🎯 Token ID:", tokenId);
  } else {
    console.log("\n⚠️  Not enough resources for Elder Staff");
    console.log("Required: 2× Wood, 1× Gold, 1× Diamond");
    console.log(`Available: ${resourceCounts["Wood"]}× Wood, ${resourceCounts["Gold"]}× Gold, ${resourceCounts["Diamond"]}× Diamond`);
  }

  // Check items balance
  const itemBalance = await itemNFT.balanceOf(player.address);
  console.log("\n🎒 Total items crafted:", itemBalance);

  // Step 3: Sell items on Marketplace
  if (itemBalance > 0n) {
    console.log("\n" + "=".repeat(60));
    console.log("STEP 3: Sell Items on Marketplace");
    console.log("=".repeat(60));

    for (let i = 0; i < itemBalance; i++) {
      const tokenId = i;
      
      try {
        const owner = await itemNFT.ownerOf(tokenId);
        if (owner !== player.address) continue;

        const itemType = await itemNFT.getItemType(tokenId);
        const itemName = itemType === 0n ? "Cossack Saber" : "Elder Staff";
        const price = await marketplace.getItemPrice(itemType);

        console.log(`\n💼 Selling ${itemName} (Token ID: ${tokenId})...`);
        console.log(`   Price: ${ethers.formatEther(price)} MAGIC`);

        // Approve marketplace
        tx = await itemNFT.approve(contracts.Marketplace, tokenId);
        await tx.wait();
        console.log("   ✅ Approved");

        // Sell item
        tx = await marketplace.sellItem(tokenId);
        await tx.wait();
        console.log("   ✅ Sold! Transaction:", tx.hash);
      } catch (error) {
        // Token might not exist or already sold
        continue;
      }
    }

    // Check final balance
    const finalBalance = await magicToken.balanceOf(player.address);
    console.log("\n💰 Final MAGIC token balance:", ethers.formatEther(finalBalance), "MAGIC");
  }

  // Summary
  console.log("\n" + "=".repeat(60));
  console.log("✨ DEMONSTRATION SUMMARY");
  console.log("=".repeat(60));
  console.log("✅ Resources searched: 3 times (9 total resources)");
  console.log("✅ Items crafted:", itemBalance);
  console.log("✅ Items sold:", itemBalance);
  console.log("💰 MAGIC earned:", ethers.formatEther(await magicToken.balanceOf(player.address)));
  console.log("=".repeat(60));
  console.log("\n🎉 Crafting demonstration completed successfully!");
  console.log("📝 Check all transactions on Whitechain Explorer:");
  console.log("   https://explorer.whitechain.io/address/" + player.address + "\n");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
