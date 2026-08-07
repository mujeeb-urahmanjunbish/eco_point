// qr service
const QRCode = require("qrcode");
const crypto = require("crypto");

// Create QR payload signed with backend secret (simple HMAC)
function generateQr(data) {
  // data: { userId, amount, source, createdAt }
  const payload = JSON.stringify(data);
  const secret = process.env.JWT_SECRET || "dev_secret";
  const hmac = crypto.createHmac("sha256", secret).update(payload).digest("hex");
  return { payload, signature: hmac };
}

async function toDataURL(payloadObj) {
  const str = JSON.stringify(payloadObj);
  return QRCode.toDataURL(str);
}

function verifyQr(obj) {
  try {
    const secret = process.env.JWT_SECRET || "dev_secret";
    const expected = crypto.createHmac("sha256", secret).update(obj.payload).digest("hex");
    return expected === obj.signature;
  } catch (err) {
    return false;
  }
}

module.exports = { generateQr, toDataURL, verifyQr };
