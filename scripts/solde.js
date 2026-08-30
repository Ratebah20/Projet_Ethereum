const hre = require("hardhat");

// Affiche l'adresse utilisee et son solde en ETH de test
async function main() {
  const [compte] = await hre.ethers.getSigners();
  const solde = await hre.ethers.provider.getBalance(compte.address);
  console.log("Adresse :", compte.address);
  console.log("Solde   :", hre.ethers.formatEther(solde), "ETH");
}

main().catch((erreur) => {
  console.error(erreur);
  process.exitCode = 1;
});
