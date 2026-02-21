# Week 5 Smart Contracts
A Collection of all the Samrt Contract written and deployed in Week 5 for Web3Bridge Cohort XIV

## Deployed Contract Addresses
All Smart Contract are deployed on Lisk Sepolia

| Contract            | Address                                      |
|---------------------|----------------------------------------------|
| TODO-Contract       | `0xC7075065036614117F9408198284D034279D7166` |
| ERC20-Contract      | `0xCf1aC3da9BF424D160A43180089173AdC5092a8d` |
| SaveEther-Contract  | `0xBc4b5f099C7DD1cdFa36d5B95e537a273bDa4Fbb` |
| SaveAssets-Contract | `0x05Af80AD823e3Ccaee617d7C14E04aC6FA78A01e` |

## Project Structure
```
├── ERC20-Contract/
│   ├── script/
│   ├── src/
│   └── foundry.toml
|
├── NexusSchool-Contract/
│   ├── script/
│   ├── src/
│   └── foundry.toml
│
├── SaveAssets-Contract/
│   ├── script/
│   ├── src/
│   └── foundry.toml
|
├── SaveEther-Contract/
│   ├── script/
│   ├── src/
│   └── foundry.toml
|
├── Todo-Contract/
│   ├── script/
│   ├── src/
│   └── foundry.toml
│
└── README.md
```

## How to Deploy
### Using Foundry

```
forge script script/Owner.s.sol \
--rpc-url <RPC_URL> \
--private-key <PRIVATE_KEY> \
--broadcast \
--verify
```
