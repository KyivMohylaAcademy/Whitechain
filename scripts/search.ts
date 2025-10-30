import { ethers } from "hardhat";

async function main() {
  const [user] = await ethers.getSigners();

  const SEARCH_ADDR = process.env.SEARCH_ADDR as string;
  const RES1155_ADDR = process.env.RES1155_ADDR as string;

  if (!SEARCH_ADDR || !RES1155_ADDR) {
    throw new Error("Provide SEARCH_ADDR and RES1155_ADDR in env");
  }

  const search = await ethers.getContractAt("Search", SEARCH_ADDR);
  const resources = await ethers.getContractAt("ResourceNFT1155", RES1155_ADDR);

  console.log(`Caller: ${user.address}`);
  const tx = await search.search();
  const receipt = await tx.wait();
  console.log("search() tx:", receipt?.hash);

  const ids = [0, 1, 2, 3, 4, 5];
  const balances = await resources.balanceOfBatch(
    Array(ids.length).fill(user.address),
    ids
  );
  console.log(
    "Balances [WOOD,IRON,GOLD,LEATHER,STONE,DIAMOND]:",
    balances.map((b) => b.toString())
  );
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
