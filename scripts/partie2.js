const hre = require("hardhat");

// 2ième partie : découverte de ERC-20
// Le DEX vend des jetons contre des ether (buy) et les rachète (approve + sell)
async function main() {

  const [utilisateur] = await hre.ethers.getSigners();

  const DEX = await hre.ethers.getContractFactory("DEX");
  const dex = await DEX.deploy();
  await dex.waitForDeployment();

  const token = await hre.ethers.getContractAt("ERC20Basic", await dex.token());

  console.log("DEX deploye a l'adresse   :", await dex.getAddress());
  console.log("Jeton deploye a l'adresse :", await token.getAddress());
  console.log("Jetons detenus par le DEX :", hre.ethers.formatEther(await token.balanceOf(await dex.getAddress())));
  console.log();

  console.log("--- Achat de 0.01 jeton contre 0.01 ether (transfer) ---");
  await (await dex.buy({ value: hre.ethers.parseEther("0.01") })).wait();
  console.log("Jetons de l'utilisateur   :", hre.ethers.formatEther(await token.balanceOf(utilisateur.address)));
  console.log("Jetons detenus par le DEX :", hre.ethers.formatEther(await token.balanceOf(await dex.getAddress())));
  console.log();

  console.log("--- Revente de 0.005 jeton (approve puis transferFrom) ---");
  await (await token.approve(await dex.getAddress(), hre.ethers.parseEther("0.005"))).wait();
  console.log("Autorisation donnee au DEX:", hre.ethers.formatEther(await token.allowance(utilisateur.address, await dex.getAddress())));
  await (await dex.sell(hre.ethers.parseEther("0.005"))).wait();
  console.log("Jetons de l'utilisateur   :", hre.ethers.formatEther(await token.balanceOf(utilisateur.address)));
  console.log("Jetons detenus par le DEX :", hre.ethers.formatEther(await token.balanceOf(await dex.getAddress())));
}

main().catch((erreur) => {
  console.error(erreur);
  process.exitCode = 1;
});
