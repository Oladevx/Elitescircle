import { Controller, Get, Query, BadRequestException } from '@nestjs/common';
import { StoreService } from './store.service';

@Controller('api/v1/store')
export class StoreController {
  constructor(private readonly storeService: StoreService) {}

  @Get('download-url')
  async getDownloadUrl(@Query('purchaseId') purchaseId: string, @Query('buyerId') buyerId: string) {
    if (!purchaseId || !buyerId) {
      throw new BadRequestException('purchaseId and buyerId query parameters are required');
    }
    return this.storeService.getDownloadUrl(purchaseId, buyerId);
  }
}
