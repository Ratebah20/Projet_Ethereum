const hre = require("hardhat");

// 3ième partie : découverte de ERC-721
// Le vendeur met un objet ERC-721 en vente, l'acheteur le paie en jetons ERC-20
async function statut(marche, annonce) {
  const trade = await marche.getTrade(annonce);
  return hre.ethers.decodeBytes32String(trade[3]);
}

async function main() {

  const [deployeur, vendeur, acheteur] = await hre.ethers.getSigners();

  // le jeton ERC-20 sert de monnaie : tout le stock va a l'acheteur
  const monnaie = await (await hre.ethers.getContractFactory("ERC20Basic")).connect(acheteur).deploy();
  await monnaie.waitForDeployment();

  const objets = await (await hre.ethers.getContractFactory("ItemToken")).deploy();
  await objets.waitForDeployment();

  const Marketplace = await hre.ethers.getContractFactory("Marketplace");
  const marche = await Marketplace.deploy(await monnaie.getAddress(), await objets.getAddress());
  await marche.waitForDeployment();

  console.log("Marche deploye a l'adresse :", await marche.getAddress());

  await (await objets.mint(vendeur.address)).wait();
  console.log("Objet 0 appartient a       :", await objets.ownerOf(0), "(vendeur)");
  console.log();

  console.log("--- Mise en vente au prix de 2 jetons (openTrade) ---");
  await (await objets.connect(vendeur).approve(await marche.getAddress(), 0)).wait();
  await (await marche.connect(vendeur).openTrade(0, hre.ethers.parseEther("2"))).wait();
  console.log("Objet 0 appartient a       :", await objets.ownerOf(0), "(marche = sequestre)");
  console.log("Statut de l'annonce 0      :", await statut(marche, 0));
  console.log();

  console.log("--- Achat de l'annonce 0 (approve puis executeTrade) ---");
  await (await monnaie.connect(acheteur).approve(await marche.getAddress(), hre.ethers.parseEther("2"))).wait();
  await (await marche.connect(acheteur).executeTrade(0)).wait();
  console.log("Objet 0 appartient a       :", await objets.ownerOf(0), "(acheteur)");
  console.log("Jetons du vendeur          :", hre.ethers.formatEther(await monnaie.balanceOf(vendeur.address)));
  console.log("Jetons de l'acheteur       :", hre.ethers.formatEther(await monnaie.balanceOf(acheteur.address)));
  console.log("Statut de l'annonce 0      :", await statut(marche, 0));
}

main().catch((erreur) => {
  console.error(erreur);
  process.exitCode = 1;
});
