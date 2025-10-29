
import { ethers } from "hardhat";
async function main() {
  const [signer] = await ethers.getSigners();
  console.log("Address:", signer.address);
  const bal = await ethers.provider.getBalance(signer.address);
  console.log("WBT balance (wei):", bal.toString());
}
main().catch(console.error);
