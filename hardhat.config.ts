import { HardhatUserConfig } from "hardhat/config";
import "@nomicfoundation/hardhat-toolbox";
import "@nomicfoundation/hardhat-verify";
import "solidity-coverage";
import * as dotenv from "dotenv";

dotenv.config();

const config: HardhatUserConfig = {
  solidity: {
    version: "0.8.24",
    settings: {
      optimizer: {
        enabled: true,
        runs: 200,
      },
    },
  },
  networks: {
    hardhat: {
      chainId: 31337,
    },
    whitechain: {
      url: process.env.WHITECHAIN_RPC_URL || "https://rpc.whitechain.io",
      chainId: 2625,
      accounts: process.env.PRIVATE_KEY ? [process.env.PRIVATE_KEY] : [],
    },
  },
  etherscan: {
    apiKey: {
      whitechain: process.env.WHITECHAIN_API_KEY || "no-api-key-needed",
    },
    customChains: [
      {
        network: "whitechain",
        chainId: 2625,
        urls: {
          apiURL: "https://explorer.whitechain.io/api",
          browserURL: "https://explorer.whitechain.io",
        },
      },
    ],
  },
  gasReporter: {
    enabled: process.env.REPORT_GAS === "true",
    currency: "USD",
  },
  paths: {
    sources: "./contracts",
    tests: "./test",
    cache: "./cache",
    artifacts: "./artifacts",
  },
};

export default config;
