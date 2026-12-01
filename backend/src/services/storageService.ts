import crypto from 'crypto';
import fs from 'fs';
import path from 'path';
import { v2 as cloudinary } from 'cloudinary';
import multer from 'multer';
import { env } from '../config/env';
import { AppError } from '../middleware/errorHandler';

const ALLOWED_MIME_TYPES = new Set(['image/jpeg', 'image/png', 'image/webp']);
const MAX_FILE_SIZE_BYTES = 5 * 1024 * 1024; // 5 MB

export const uploadDir = path.resolve(process.cwd(), 'uploads');
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

if (env.cloudinary.isConfigured) {
  cloudinary.config({
    cloud_name: env.cloudinary.cloudName,
    api_key: env.cloudinary.apiKey,
    api_secret: env.cloudinary.apiSecret,
  });
}

export const imageUploadMiddleware = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: MAX_FILE_SIZE_BYTES,
    files: 5,
  },
  fileFilter: (_req, file, cb) => {
    if (!ALLOWED_MIME_TYPES.has(file.mimetype)) {
      cb(new AppError('Only JPEG, PNG, and WebP images are allowed', 400, 'INVALID_FILE_TYPE'));
      return;
    }
    cb(null, true);
  },
});

function extensionFromMime(mime: string): string {
  switch (mime) {
    case 'image/png':
      return '.png';
    case 'image/webp':
      return '.webp';
    default:
      return '.jpg';
  }
}

export async function storeUploadedImage(
  file: Express.Multer.File,
  folder = 'garments'
): Promise<{ url: string; storageProvider: 'cloudinary' | 'local' }> {
  if (env.cloudinary.isConfigured) {
    const result = await new Promise<{ secure_url: string }>((resolve, reject) => {
      const stream = cloudinary.uploader.upload_stream(
        {
          folder: `secondstitch/${folder}`,
          resource_type: 'image',
        },
        (error, res) => {
          if (error || !res) {
            reject(error || new Error('Cloudinary upload failed'));
            return;
          }
          resolve(res);
        }
      );
      stream.end(file.buffer);
    });

    return { url: result.secure_url, storageProvider: 'cloudinary' };
  }

  const safeFolder = folder.replace(/[^a-zA-Z0-9_-]/g, '');
  const targetDir = path.join(uploadDir, safeFolder);
  if (!fs.existsSync(targetDir)) {
    fs.mkdirSync(targetDir, { recursive: true });
  }

  const filename = `${Date.now()}-${crypto.randomBytes(6).toString('hex')}${extensionFromMime(file.mimetype)}`;
  const targetPath = path.join(targetDir, filename);
  await fs.promises.writeFile(targetPath, file.buffer);

  return {
    url: `/uploads/${safeFolder}/${filename}`,
    storageProvider: 'local',
  };
}
