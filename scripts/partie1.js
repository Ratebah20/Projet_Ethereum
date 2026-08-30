const hre = require("hardhat");

// 1ère partie : découverte de l'outillage et des contrats intelligents
// Déployer le contrat HelloWorld, lire son message, le modifier, le relire
async function main() {

  const HelloWorld = await hre.ethers.getContractFactory("HelloWorld");
  const helloWorld = await HelloWorld.deploy("Hello World!");
  await helloWorld.waitForDeployment();

  console.log("Contrat deploye a l'adresse :", await helloWorld.getAddress());
  console.log("Message lu                  :", await helloWorld.message());

  const transaction = await helloWorld.update("Bonjour la blockchain !");
  await transaction.wait();

  console.log("Transaction update          :", transaction.hash);
  console.log("Nouveau message lu          :", await helloWorld.message());
}

main().catch((erreur) => {
  console.error(erreur);
  process.exitCode = 1;
});
