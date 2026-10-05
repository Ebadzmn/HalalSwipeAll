import { env } from './env.config';
import { logger } from './logger';

export const s3Config = {
  accessKeyId: env.AWS_ACCESS_KEY_ID,
  secretAccessKey: env.AWS_SECRET_ACCESS_KEY,
  region: env.AWS_REGION,
  bucketName: env.AWS_S3_BUCKET_NAME,
};

export const getPreSignedUploadUrl = async (
  fileName: string,
  contentType: string,
): Promise<{ uploadUrl: string; fileUrl: string }> => {
  logger.info(`Generating pre-signed URL for ${fileName} (${contentType})`);
  // Mock pre-signed URL generator or AWS S3 SDK v3 PutObjectCommand integration
  const mockUploadUrl = `https://${s3Config.bucketName}.s3.${s3Config.region}.amazonaws.com/uploads/${Date.now()}_${fileName}`;
  return {
    uploadUrl: mockUploadUrl,
    fileUrl: mockUploadUrl.split('?')[0],
  };
};
