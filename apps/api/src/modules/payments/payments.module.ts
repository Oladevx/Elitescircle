import { Module } from '@nestjs/common';
import { PaymentsController } from './payments.controller';
import { PaymentsService } from './payments.service';
import { CouponsService } from './coupons.service';
import { PaymentProviderFactory } from './services/payment-provider-factory.service';
import { PaymentReconciliationService } from './services/payment-reconciliation.service';
import { PaystackPaymentAdapter } from './adapters/paystack.adapter';
import { FlutterwavePaymentAdapter } from './adapters/flutterwave.adapter';
import { StripePaymentAdapter } from './adapters/stripe.adapter';

@Module({
  controllers: [PaymentsController],
  providers: [
    PaymentsService,
    CouponsService,
    PaymentProviderFactory,
    PaymentReconciliationService,
    PaystackPaymentAdapter,
    FlutterwavePaymentAdapter,
    StripePaymentAdapter,
  ],
  exports: [PaymentsService, CouponsService, PaymentProviderFactory],
})
export class PaymentsModule {}
