import { getPreSignedUploadUrl } from '../../config/s3';

export class MediaService {
  async generateUploadSignature(fileName: string, contentType: string) {
    return getPreSignedUploadUrl(fileName, contentType);
  }
}
