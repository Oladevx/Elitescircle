import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Query,
  Request,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth } from '@nestjs/swagger';
import { DigitalStoreService } from './digital-store.service';
import { CreateProductDto } from './dto/create-product.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@Controller('store')
@UseGuards(SupabaseJwtGuard)
@ApiBearerAuth()
export class DigitalStoreController {
  constructor(private readonly digitalStoreService: DigitalStoreService) {}

  @Post('products')
  async createProduct(
    @Request() req: any,
    @Body() dto: CreateProductDto,
  ) {
    const mentorId = req.user.sub as string;
    const mentorRole = (req.user.user_metadata?.role_primary as string) ?? 'student';
    return this.digitalStoreService.createProduct(mentorId, mentorRole, dto);
  }

  @Get('products')
  async getCatalog(@Query('page') page?: string, @Query('limit') limit?: string) {
    return this.digitalStoreService.getCatalog({ page: Number(page), limit: Number(limit) });
  }

  @Post('products/:id/purchase')
  async purchaseProduct(
    @Param('id') id: string,
    @Request() req: any,
  ) {
    const buyerId = req.user.sub as string;
    return this.digitalStoreService.purchaseProduct(buyerId, { productId: id });
  }

  @Get('products/:id/download')
  async getSignedDownloadUrl(
    @Param('id') id: string,
    @Request() req: any,
  ) {
    const buyerId = req.user.sub as string;
    const userRole = (req.user.user_metadata?.role_primary as string) ?? 'student';
    return this.digitalStoreService.getSignedDownloadUrl(buyerId, userRole, id);
  }
}
