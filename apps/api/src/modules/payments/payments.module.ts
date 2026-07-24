import { Module } from '@nestjs/common';
import { PaymentsController } from './payments.controller';
import { PaymentsService } from './payments.service';
import { PaymentProviderFactory } from './services/payment-provider-factory.service';
import { PaystackPaymentAdapter } from './adapters/paystack.adapter';
import { FlutterwavePaymentAdapter } from './adapters/flutterwave.adapter';
import { StripePaymentAdapter } from './adapters/stripe.adapter';

@Module({
  controllers: [PaymentsController],
  providers: [
    PaymentsService,
    PaymentProviderFactory,
    PaystackPaymentAdapter,
    FlutterwavePaymentAdapter,
    StripePaymentAdapter,
  ],
  exports: [PaymentsService, PaymentProviderFactory],
})
export class PaymentsModule {}
