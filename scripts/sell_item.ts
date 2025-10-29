import { ethers } from "hardhat";

/**
 * Спалює NFT у маркетплейсі та мінтить користувачу MAGIC на гаманець.
 */
async function main() {
  const [user] = await ethers.getSigners();

  const MARKET_ADDR = process.env.MARKET_ADDR as string;
  const SABRE_ADDR = process.env.SABRE_ADDR as string; 
  const STAFF_ADDR = process.env.STAFF_ADDR as string; 

  const ITEM_KIND = process.env.ITEM_KIND || "sabre"; 
  const TOKEN_ID = BigInt(process.env.TOKEN_ID || "0");

  if (!MARKET_ADDR || TOKEN_ID === BigInt(0)) {
    throw new Error("Provide MARKET_ADDR and TOKEN_ID");
  }

  const marketplace = await ethers.getContractAt("Marketplace", MARKET_ADDR);

  console.log(`Caller: ${user.address}`);
  if (ITEM_KIND === "sabre") {
    const tx = await marketplace.sellSabre(TOKEN_ID);
    const rc = await tx.wait();
    console.log("sellSabre() tx:", rc?.hash);
  } else {
    const tx = await marketplace.sellStaff(TOKEN_ID);
    const rc = await tx.wait();
    console.log("sellStaff() tx:", rc?.hash);
  }

  console.log("Done. Check MAGIC balance in wallet.");
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
