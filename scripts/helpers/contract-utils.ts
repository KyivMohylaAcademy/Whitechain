import { ethers } from "hardhat";
import * as fs from "fs";
import * as path from "path";

/**
 * Load deployment data from JSON file
 */
export function loadDeployment(network: string = "whitechain-testnet") {
  const deploymentPath = path.join(__dirname, "..", "..", "deployments", `${network}.json`);
  
  if (!fs.existsSync(deploymentPath)) {
    throw new Error(`Deployment file not found: ${deploymentPath}`);
  }

  return JSON.parse(fs.readFileSync(deploymentPath, "utf8"));
}

/**
 * Save deployment data to JSON file
 */
export function saveDeployment(data: any, network: string = "whitechain-testnet") {
  const deploymentsDir = path.join(__dirname, "..", "..", "deployments");
  
  if (!fs.existsSync(deploymentsDir)) {
    fs.mkdirSync(deploymentsDir, { recursive: true });
  }

  const deploymentPath = path.join(deploymentsDir, `${network}.json`);
  fs.writeFileSync(deploymentPath, JSON.stringify(data, null, 2));
  
  return deploymentPath;
}

/**
 * Wait for transaction with retries
 */
export async function waitForTransaction(tx: any, confirmations: number = 1) {
  console.log(`⏳ Waiting for transaction: ${tx.hash}`);
  const receipt = await tx.wait(confirmations);
  console.log(`✅ Transaction confirmed in block: ${receipt.blockNumber}`);
  return receipt;
}

/**
 * Get contract instance by name
 */
export async function getContract(contractName: string, address: string) {
  return await ethers.getContractAt(contractName, address);
}

/**
 * Display account balance
 */
export async function displayBalance(address: string) {
  const balance = await ethers.provider.getBalance(address);
  console.log(`💰 Balance: ${ethers.formatEther(balance)} ETH`);
}

/**
 * Delay execution
 */
export function delay(ms: number): Promise<void> {
  return new Promise(resolve => setTimeout(resolve, ms));
}
