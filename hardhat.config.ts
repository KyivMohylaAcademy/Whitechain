import { HardhatUserConfig } from "hardhat/config";
import "@nomicfoundation/hardhat-toolbox";
import * as dotenv from "dotenv";
dotenv.config();

const config: HardhatUserConfig = {
  solidity: {
    version: "0.8.24",
    settings: { optimizer: { enabled: true, runs: 200 } }
  },
  networks: {
    whitechainTestnet: {
      url: process.env.WHITECHAIN_TESTNET_RPC || "https://rpc-testnet.whitechain.io",
      chainId: 2625,
      accounts: process.env.PRIVATE_KEY ? [process.env.PRIVATE_KEY] : []
    }
  },
    typechain: {
    outDir: "typechain-types",
    target: "ethers-v6"
  }
};
export default config;
