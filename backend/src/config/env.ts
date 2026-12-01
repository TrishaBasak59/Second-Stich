import dotenv from 'dotenv';

dotenv.config();

const requiredEnvVars = ['JWT_ACCESS_SECRET', 'JWT_REFRESH_SECRET', 'MONGODB_URI'];

for (const key of requiredEnvVars) {
  if (!process.env[key] && process.env.NODE_ENV !== 'test') {
    throw new Error(`Missing required environment variable: ${key}`);
  }
}

export const env = {
  nodeEnv: process.env.NODE_ENV || 'development',
  port: Number(process.env.PORT || 5000),
  corsOrigin: process.env.CORS_ORIGIN || process.env.CORS_ORIGINS || '*',
  mongodbUri: process.env.MONGODB_URI || 'mongodb://127.0.0.1:27017/secondstitch',
  jwtAccessSecret: process.env.JWT_ACCESS_SECRET || 'test_access_secret_only',
  jwtRefreshSecret: process.env.JWT_REFRESH_SECRET || 'test_refresh_secret_only',
  jwtAccessExpiresIn: process.env.JWT_ACCESS_EXPIRES_IN || '15m',
  jwtRefreshExpiresIn: process.env.JWT_REFRESH_EXPIRES_IN || '30d',
  cloudinary: {
    cloudName: process.env.CLOUDINARY_CLOUD_NAME || '',
    apiKey: process.env.CLOUDINARY_API_KEY || '',
    apiSecret: process.env.CLOUDINARY_API_SECRET || '',
    get isConfigured(): boolean {
      return Boolean(this.cloudName && this.apiKey && this.apiSecret);
    },
  },
  firebase: {
    serviceAccountPath: process.env.FIREBASE_SERVICE_ACCOUNT_PATH || '',
    serviceAccountJson: process.env.FIREBASE_SERVICE_ACCOUNT_JSON || '',
    projectId: process.env.FIREBASE_PROJECT_ID || '',
    clientEmail: process.env.FIREBASE_CLIENT_EMAIL || '',
    privateKey: (process.env.FIREBASE_PRIVATE_KEY || '').replace(/\\n/g, '\n'),
    get isConfigured(): boolean {
      return Boolean(
        this.serviceAccountPath ||
          this.serviceAccountJson ||
          (this.projectId && this.clientEmail && this.privateKey)
      );
    },
  },
  googleMapsApiKey: process.env.GOOGLE_MAPS_API_KEY || '',
};
