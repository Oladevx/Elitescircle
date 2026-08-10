import { Module } from '@nestjs/common';
import { MentorSubscriptionsService } from './mentor-subscriptions.service';
import { MentorSubscriptionsController } from './mentor-subscriptions.controller';
import { PaymentProviderFactory } from '../payments/services/payment-provider-factory.service';
import { PaystackPaymentAdapter } from '../payments/adapters/paystack.adapter';
import { FlutterwavePaymentAdapter } from '../payments/adapters/flutterwave.adapter';
import { StripePaymentAdapter } from '../payments/adapters/stripe.adapter';

@Module({
  controllers: [MentorSubscriptionsController],
  providers: [
    MentorSubscriptionsService,
    PaymentProviderFactory,
    PaystackPaymentAdapter,
    FlutterwavePaymentAdapter,
    StripePaymentAdapter,
  ],
  exports: [MentorSubscriptionsService],
})
export class MentorSubscriptionsModule {}
