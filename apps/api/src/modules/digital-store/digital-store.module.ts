import { Module } from '@nestjs/common';
import { DigitalStoreController } from './digital-store.controller';
import { DigitalStoreService } from './digital-store.service';

@Module({
  controllers: [DigitalStoreController],
  providers: [DigitalStoreService],
  exports: [DigitalStoreService],
})
export class DigitalStoreModule {}
