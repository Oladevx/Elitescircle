import {
  Controller,
  Post,
  Body,
  Param,
  Headers,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { Throttle } from '@nestjs/throttler';
import { PaymentsService } from './payments.service';
import { CreatePaymentIntentDto } from './dto/create-payment-intent.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('payments')
@Controller('payments')
export class PaymentsController {
  constructor(private readonly paymentsService: PaymentsService) {}

  @Post('intent')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Initialize a provider-agnostic payment intent for program enrollment checkout' })
  async createPaymentIntent(
    @Req() req: any,
    @Body() dto: CreatePaymentIntentDto,
  ) {
    return this.paymentsService.createPaymentIntent(req.user.sub, dto);
  }

  @Post('webhook/:provider')
  @Throttle({ short: { limit: 20, ttl: 1000 } })
  @ApiOperation({ summary: 'Receive and verify provider webhook events (Paystack, Flutterwave, Stripe)' })
  async handleWebhook(
    @Param('provider') provider: string,
    @Headers() headers: any,
    @Req() req: any,
    @Body() body: any,
  ) {
    // Signature verification must use the exact bytes sent by the provider.
    const rawBody = req.rawBody ?? body;
    return this.paymentsService.handleWebhook(provider, headers, rawBody);
  }
}
