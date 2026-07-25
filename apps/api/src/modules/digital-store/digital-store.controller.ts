import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Request,
} from '@nestjs/common';
import { DigitalStoreService } from './digital-store.service';
import { CreateProductDto } from './dto/create-product.dto';
import { PurchaseProductDto } from './dto/purchase-product.dto';

@Controller('store')
export class DigitalStoreController {
  constructor(private readonly digitalStoreService: DigitalStoreService) {}

  @Post('products')
  async createProduct(
    @Request() req: any,
    @Body() dto: CreateProductDto,
  ) {
    const mentorId = req.user?.id || 'mentor-id';
    const mentorRole = req.user?.role || 'mentor';
    return this.digitalStoreService.createProduct(mentorId, mentorRole, dto);
  }

  @Get('products')
  async getCatalog() {
    return this.digitalStoreService.getCatalog();
  }

  @Post('products/:id/purchase')
  async purchaseProduct(
    @Param('id') id: string,
    @Request() req: any,
  ) {
    const buyerId = req.user?.id || 'demo-user-id';
    return this.digitalStoreService.purchaseProduct(buyerId, { productId: id });
  }

  @Get('products/:id/download')
  async getSignedDownloadUrl(
    @Param('id') id: string,
    @Request() req: any,
  ) {
    const buyerId = req.user?.id || 'demo-user-id';
    const userRole = req.user?.role || 'student';
    return this.digitalStoreService.getSignedDownloadUrl(buyerId, userRole, id);
  }
}
