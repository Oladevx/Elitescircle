import { Injectable, Logger, NotFoundException } from '@nestjs/common';
import { PaymentProvider } from '../interfaces/payment-provider.interface';
import { PaystackPaymentAdapter } from '../adapters/paystack.adapter';
import { FlutterwavePaymentAdapter } from '../adapters/flutterwave.adapter';
import { StripePaymentAdapter } from '../adapters/stripe.adapter';

@Injectable()
export class PaymentProviderFactory {
  private readonly logger = new Logger(PaymentProviderFactory.name);

  constructor(
    private readonly paystackAdapter: PaystackPaymentAdapter,
    private readonly flutterwaveAdapter: FlutterwavePaymentAdapter,
    private readonly stripeAdapter: StripePaymentAdapter,
  ) {}

  /**
   * Resolves the appropriate payment provider adapter based on mentor payout country, currency, or explicit override.
   */
  getProvider(options: {
    currency?: string;
    country?: string;
    overrideProvider?: 'paystack' | 'flutterwave' | 'stripe';
  }): PaymentProvider {
    if (options.overrideProvider) {
      switch (options.overrideProvider) {
        case 'paystack':
          return this.paystackAdapter;
        case 'flutterwave':
          return this.flutterwaveAdapter;
        case 'stripe':
          return this.stripeAdapter;
      }
    }

    const currency = (options.currency || 'USD').toUpperCase();
    const country = (options.country || 'US').toUpperCase();

    // African currencies / countries default to Paystack
    const africanCurrencies = ['NGN', 'GHS', 'KES', 'ZAR', 'UGX', 'RWF'];
    const africanCountries = ['NG', 'GH', 'KE', 'ZA', 'UG', 'RW'];

    if (africanCurrencies.includes(currency) || africanCountries.includes(country)) {
      this.logger.log(`Resolved Paystack adapter for regional currency ${currency} / country ${country}`);
      return this.paystackAdapter;
    }

    // Default to Stripe for international USD/GBP/EUR
    this.logger.log(`Resolved Stripe adapter for international currency ${currency} / country ${country}`);
    return this.stripeAdapter;
  }

  getAdapterByName(name: string): PaymentProvider {
    switch ((name || '').toLowerCase()) {
      case 'paystack':
        return this.paystackAdapter;
      case 'flutterwave':
        return this.flutterwaveAdapter;
      case 'stripe':
        return this.stripeAdapter;
      default:
        throw new NotFoundException(`Unknown payment provider: ${name}`);
    }
  }
}
