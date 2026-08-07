// deploy script
async function main() {
  const EcoPoints = await ethers.getContractFactory("EcoPoints");
  const eco = await EcoPoints.deploy();
  await eco.deployed();
  console.log("EcoPoints deployed to:", eco.address);
}

main().catch((err) => {
  console.error(err);
  process.exitCode = 1;
});
