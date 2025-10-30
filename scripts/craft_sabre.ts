import { ethers } from "hardhat";

/**
 * Перед запуском користувач має мати:
 * 3× IRON, 1× WOOD, 1× LEATHER
 */
async function main() {
  const [user] = await ethers.getSigners();

  const CRAFTING_ADDR = process.env.CRAFTING_ADDR as string;
  const SABRE_ADDR = process.env.SABRE_ADDR as string;

  if (!CRAFTING_ADDR || !SABRE_ADDR) {
    throw new Error("Provide CRAFTING_ADDR and SABRE_ADDR in env");
  }

  const crafting = await ethers.getContractAt("Crafting", CRAFTING_ADDR);
  const sabre = await ethers.getContractAt("ItemSabre721", SABRE_ADDR);

  console.log(`Caller: ${user.address}`);
  const tx = await crafting.craftSabre();
  const rc = await tx.wait();

  // Витягнемо tokenId з Transfer події (0x0 -> user)
  let tokenId: string | undefined;
  const transferTopic = sabre.interface.getEvent("Transfer").topicHash;
  for (const l of rc!.logs) {
    if (l.address.toLowerCase() === SABRE_ADDR.toLowerCase() && l.topics[0] === transferTopic) {
      tokenId = BigInt(l.topics[3]).toString();
      break;
    }
  }

  console.log("craftSabre() tx:", rc?.hash);
  console.log("Minted SABRE tokenId:", tokenId ?? "(parse manually in explorer)");
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
