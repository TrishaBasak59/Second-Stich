import { createApp } from './createApp';
import { connectDatabase } from './config/database';
import { env } from './config/env';
import { ensureSeedData } from './utils/seedData';

async function bootstrap() {
  await connectDatabase();
  await ensureSeedData();

  const app = createApp();
  app.listen(env.port, () => {
    console.log(`SecondStitch API running on http://localhost:${env.port}`);
  });
}

bootstrap().catch((error) => {
  console.error('Failed to start SecondStitch API:', error);
  process.exit(1);
});
