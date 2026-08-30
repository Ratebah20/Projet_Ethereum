const hre = require("hardhat");

// Envoie un peu d'ETH de test aux comptes 2 et 3 pour qu'ils puissent payer le gaz
async function main() {
  const [compte1, compte2, compte3] = await hre.ethers.getSigners();
  for (const destinataire of [compte2, compte3]) {
    const transaction = await compte1.sendTransaction({
      to: destinataire.address,
      value: hre.ethers.parseEther("0.02"),
    });
    await transaction.wait();
    console.log("0.02 ETH envoyes a", destinataire.address);
  }
}

main().catch((erreur) => {
  console.error(erreur);
  process.exitCode = 1;
});
