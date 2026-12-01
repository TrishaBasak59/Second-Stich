import { connectDatabase, disconnectDatabase } from '../config/database';
import { ensureSeedData } from './seedData';

async function runSeed() {
  await connectDatabase();
  await ensureSeedData();
  console.log('SecondStitch database seeded successfully.');
  await disconnectDatabase();
}

runSeed().catch((err) => {
  console.error('Seed failed:', err);
  process.exit(1);
});
