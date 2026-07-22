import { Controller, Post, Get, Body, Param, Headers, BadRequestException } from '@nestjs/common';
import { PaymentsService, InitializePaymentDto } from './payments.service';

@Controller('api/v1/payments')
export class PaymentsController {
  constructor(private readonly paymentsService: PaymentsService) {}

  @Post('initialize')
  async initializePayment(@Body() body: InitializePaymentDto) {
    if (!body.userId || !body.programId) {
      throw new BadRequestException('userId and programId are required');
    }
    return this.paymentsService.initializePayment(body);
  }

  @Post('webhook/:provider')
  async handleWebhook(
    @Param('provider') provider: string,
    @Headers('x-event-id') eventIdHeader: string,
    @Body() body: any,
  ) {
    const eventId = eventIdHeader || body?.id || body?.data?.id || `evt_${Date.now()}`;
    const eventType = body?.event || body?.type || 'charge.success';

    return this.paymentsService.processWebhook(provider, eventId, eventType, body);
  }

  @Get('verify/:providerTxId')
  async verifyPayment(@Param('providerTxId') providerTxId: string) {
    return this.paymentsService.verifyPayment(providerTxId);
  }
}
