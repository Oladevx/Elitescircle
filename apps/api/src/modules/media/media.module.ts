import { Module } from '@nestjs/common';
import { MediaController } from './media.controller';
import { DownloadsController } from './downloads.controller';
import { MediaStorageService } from './media-storage.service';
import { MediaOrphanSweepService } from './media-orphan-sweep.service';
import { DownloadsService } from './downloads.service';

@Module({
  controllers: [MediaController, DownloadsController],
  providers: [MediaStorageService, MediaOrphanSweepService, DownloadsService],
  exports: [MediaStorageService, DownloadsService],
})
export class MediaModule {}
