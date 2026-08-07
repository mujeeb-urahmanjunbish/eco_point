// blockchain provider
module.exports = {
  polygonRpc: process.env.POLYGON_RPC || "https://rpc-mumbai.maticvigil.com",
  privateKey: process.env.PRIVATE_KEY || "",
  contractAddress: process.env.CONTRACT_ADDRESS || ""
};
