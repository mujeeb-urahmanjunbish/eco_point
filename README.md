# eco_point

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


# ecopoints-reward-system

Backend for EcoPoints — Node.js + Express + MongoDB + Hardhat (Polygon Mumbai)

## Quickstart
1. Copy `.env.example` to `.env` and fill values.
2. Run `npm install` in the backend root.
3. Compile + deploy contract (optional):
   - `npx hardhat compile`
   - `npx hardhat run scripts/deploy_all.js --network mumbai`
   - Copy deployed contract address into `.env` CONTRACT_ADDRESS
4. Start server:
   - `npm run dev` (development) or `npm start`.
5. Use endpoints under `/api/*`

## Local Android device development (no USB)
If you want to use a physical Android device on the same Wi‑Fi network (no USB/adb reverse):

- Recommended (fastest): set the API base URL at build/run time:
  - `flutter run --dart-define=API_BASE_URL=http://192.168.1.100:5000/api` (replace IP with your PC's LAN IP)
- Alternative: add `assets/api_config.json` with `{"apiBaseUrl":"http://<PC_IP>:5000/api"}` and rebuild the app.
- Ensure the backend is bound to 0.0.0.0 (it is by default) and that your PC's firewall allows inbound connections on port 5000.
- The app will also attempt to auto-discover the backend on the local subnet, but firewall or AP isolation may prevent discovery; using `API_BASE_URL` is the most reliable option.


## Security
- Keep `PRIVATE_KEY` secret.
- Use a dedicated backend wallet.
