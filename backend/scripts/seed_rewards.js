const mongoose = require('mongoose');
const dotenv = require('dotenv');
const Reward = require('../server/models/Rewards');

// Load env vars
dotenv.config({ path: '../.env' });
// Fallback if running from backend root
dotenv.config(); 

const rewards = [
  { title: 'Reusable Bottle', pointsRequired: 400, imageUrl: 'assets/images/Reusable Bottle.jpg' },
  { title: '10% Cafe Discount', pointsRequired: 250, imageUrl: 'assets/images/10% Cafe Discount.jpg' },
  { title: 'Tree Planting', pointsRequired: 1500, imageUrl: 'assets/images/Tree Planting.jpg' },
  { title: 'Eco Tote Bag', pointsRequired: 300, imageUrl: 'assets/images/Eco Tote Bag.jpg' },
  { title: 'Public Transit Pass', pointsRequired: 1200, imageUrl: 'assets/images/Public transit Pass.jpg' },
  { title: 'Discount Voucher', pointsRequired: 350, imageUrl: 'assets/images/Discount Voucher.jpg' },
  { title: 'Solar Lamp', pointsRequired: 2000, imageUrl: 'assets/images/sloar Lamp.jpg' },
  { title: 'Seed Pack', pointsRequired: 150, imageUrl: 'assets/images/Seed Pack.jpg' },
];

async function seed() {
  if (!process.env.MONGO_URI) {
    console.error("MONGO_URI not set");
    process.exit(1);
  }

  try {
    await mongoose.connect(process.env.MONGO_URI);
    console.log("Connected to MongoDB");

    await Reward.deleteMany({});
    console.log("Cleared existing rewards");

    await Reward.insertMany(rewards);
    console.log(`Seeded ${rewards.length} rewards`);

    process.exit(0);
  } catch (err) {
    console.error("Error seeding:", err);
    process.exit(1);
  }
}

seed();
