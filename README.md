# Projet 4BLOCKC — Ethereum

## Installation

```
npm install
cp .env.example .env      # y mettre la clé Alchemy et la clé privée MetaMask
npx hardhat compile
```

## Exécution sur le réseau local Hardhat

```
npx hardhat run scripts/partie1.js
npx hardhat run scripts/partie2.js
npx hardhat run scripts/partie3.js
```

## Exécution sur le testnet Sepolia

```
npx hardhat run scripts/partie1.js --network sepolia
```

## Contenu

| Fichier | Partie |
|---|---|
| `contracts/HelloWorld.sol` | 1 — contrat « Hello World » |
| `contracts/ERC20Basic.sol` | 2 — squelette de jeton ERC-20 |
| `contracts/DEX.sol` | 2 — transferts et approbation depuis un contrat |
| `contracts/ItemToken.sol` | 3 — jeton ERC-721 |
| `contracts/Marketplace.sol` | 3 — marché ERC-721 |
| `rapport.md` | rapport d'expérience |
