import { Injectable, InternalServerErrorException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { S3Client, PutObjectCommand, GetObjectCommand } from '@aws-sdk/client-s3';
import { getSignedUrl } from '@aws-sdk/s3-request-presigner';

@Injectable()
export class StorageService {
  private s3Client: S3Client;
  private bucketName: string;

  constructor(private configService: ConfigService) {
    const accountId = this.configService.get<string>('R2_ACCOUNT_ID') || 'mock-account-id';
    const accessKeyId = this.configService.get<string>('R2_ACCESS_KEY_ID') || 'mock-access-key';
    const secretAccessKey = this.configService.get<string>('R2_SECRET_ACCESS_KEY') || 'mock-secret-key';

    this.bucketName = this.configService.get<string>('R2_BUCKET_NAME') || 'kingdommentor-files';

    this.s3Client = new S3Client({
      region: 'auto',
      endpoint: `https://${accountId}.r2.cloudflarestorage.com`,
      credentials: {
        accessKeyId,
        secretAccessKey,
      },
    });
  }

  async getPresignedUploadUrl(
    userId: string,
    fileCategory: 'id_document' | 'recommendation_letter',
    fileName: string,
    contentType: string,
  ): Promise<{ uploadUrl: string; key: string }> {
    try {
      const sanitizedFileName = fileName.replace(/[^a-zA-Z0-9.-]/g, '_');
      const key = `verification-docs/${userId}/${Date.now()}_${fileCategory}_${sanitizedFileName}`;

      const command = new PutObjectCommand({
        Bucket: this.bucketName,
        Key: key,
        ContentType: contentType,
      });

      const uploadUrl = await getSignedUrl(this.s3Client, command, { expiresIn: 900 }); // 15 mins

      return { uploadUrl, key };
    } catch (error) {
      throw new InternalServerErrorException(`Failed to generate presigned upload URL: ${error.message}`);
    }
  }

  async getPresignedReadUrl(key: string): Promise<string> {
    try {
      const command = new GetObjectCommand({
        Bucket: this.bucketName,
        Key: key,
      });

      return await getSignedUrl(this.s3Client, command, { expiresIn: 3600 }); // 1 hour
    } catch (error) {
      throw new InternalServerErrorException(`Failed to generate read URL: ${error.message}`);
    }
  }
}
