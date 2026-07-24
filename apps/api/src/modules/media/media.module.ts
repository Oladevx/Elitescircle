import { Module } from '@nestjs/common';
import { MediaController } from './media.controller';
import { MediaStorageService } from './media-storage.service';
import { MediaOrphanSweepService } from './media-orphan-sweep.service';

@Module({
  controllers: [MediaController],
  providers: [MediaStorageService, MediaOrphanSweepService],
  exports: [MediaStorageService],
})
export class MediaModule {}
