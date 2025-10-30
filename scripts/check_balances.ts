import "dotenv/config";
import { ethers } from "hardhat";

async function main() {
  const [me] = await ethers.getSigners();
  const RES1155_ADDR = process.env.RES1155_ADDR!;
  const res1155 = await ethers.getContractAt("ResourceNFT1155", RES1155_ADDR);

  const ids = [0,1,2,3,4,5]; // WOOD, IRON, GOLD, LEATHER, STONE, DIAMOND
  const bals = await res1155.balanceOfBatch(Array(ids.length).fill(me.address), ids);
  console.log("Addr:", me.address);
  console.log("Balances [WOOD,IRON,GOLD,LEATHER,STONE,DIAMOND] =", bals.map(b => b.toString()));
}

main().catch(console.error);
