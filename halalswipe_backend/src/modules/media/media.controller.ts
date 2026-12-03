import fs from 'fs';
import path from 'path';
import { Request, Response } from 'express';
import { MediaService } from './media.service';
import { ResponseBuilder } from '../../common/utils/response-builder';
import { HttpStatus } from '../../common/constants/http-status';

const mediaService = new MediaService();

export class MediaController {
  static getUploadUrl = async (req: Request, res: Response): Promise<void> => {
    const { fileName, contentType } = req.body;
    const data = await mediaService.generateUploadSignature(fileName || 'image.jpg', contentType || 'image/jpeg');
    ResponseBuilder.success(res, data, 'Pre-signed S3 upload URL generated');
  };

  static uploadBase64 = async (req: Request, res: Response): Promise<void> => {
    const { base64Data, extension = 'jpg' } = req.body;
    if (!base64Data) {
      res.status(400).json({ success: false, message: 'base64Data is required' });
      return;
    }

    const uploadsDir = path.join(process.cwd(), 'uploads');
    if (!fs.existsSync(uploadsDir)) {
      fs.mkdirSync(uploadsDir, { recursive: true });
    }

    const cleanBase64 = base64Data.replace(/^data:image\/\w+;base64,/, '');
    const buffer = Buffer.from(cleanBase64, 'base64');
    const filename = `media_${Date.now()}_${Math.random().toString(36).substring(7)}.${extension}`;
    const filePath = path.join(uploadsDir, filename);

    fs.writeFileSync(filePath, buffer);

    const host = req.get('x-forwarded-host') || req.get('host') || 'localhost:4002';
    const forwardedProto = req.get('x-forwarded-proto')?.split(',')[0]?.trim();
    const protocol = forwardedProto || req.protocol || 'http';
    const fileUrl = `${protocol}://${host}/uploads/${filename}`;

    ResponseBuilder.success(res, { url: fileUrl, filename }, 'Media uploaded successfully', HttpStatus.CREATED);
  };
}
