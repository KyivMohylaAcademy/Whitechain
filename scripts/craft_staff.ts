import { ethers } from "hardhat";

/**
 * Рецепт: 2× WOOD, 1× GOLD, 1× DIAMOND
 */
async function main() {
  const [user] = await ethers.getSigners();

  const CRAFTING_ADDR = process.env.CRAFTING_ADDR as string;
  const STAFF_ADDR = process.env.STAFF_ADDR as string;

  if (!CRAFTING_ADDR || !STAFF_ADDR) {
    throw new Error("Provide CRAFTING_ADDR and STAFF_ADDR in env");
  }

  const crafting = await ethers.getContractAt("Crafting", CRAFTING_ADDR);
  const staff = await ethers.getContractAt("ItemStaff721", STAFF_ADDR);

  console.log(`Caller: ${user.address}`);
  const tx = await crafting.craftStaff();
  const rc = await tx.wait();

  let tokenId: string | undefined;
  const transferTopic = staff.interface.getEvent("Transfer").topicHash;
  for (const l of rc!.logs) {
    if (l.address.toLowerCase() === STAFF_ADDR.toLowerCase() && l.topics[0] === transferTopic) {
      tokenId = BigInt(l.topics[3]).toString();
      break;
    }
  }

  console.log("craftStaff() tx:", rc?.hash);
  console.log("Minted STAFF tokenId:", tokenId ?? "(parse manually in explorer)");
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
