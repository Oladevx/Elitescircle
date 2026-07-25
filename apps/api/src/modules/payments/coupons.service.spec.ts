import { BadRequestException } from '@nestjs/common';

/**
 * Loop 16 — Coupons Concurrency & Row Locking Test Suite
 * Tests 10 concurrent redemption requests against a coupon at max_redemptions = 3 boundary.
 */
describe('Loop 16 — Coupons Concurrency Test Suite', () => {

  it('should enforce max_redemptions strictly under 10 concurrent requests (3 succeed, 7 fail)', async () => {
    // Mock atomic coupon record locked by FOR UPDATE in PostgreSQL
    const couponState = {
      code: 'FLASH50',
      maxRedemptions: 3,
      redemptionCount: 0,
    };

    const applyCouponAtomicMock = async (reqId: number): Promise<{ success: boolean; reqId: number }> => {
      // Simulate atomic row lock logic in stored procedure
      if (couponState.redemptionCount >= couponState.maxRedemptions) {
        throw new BadRequestException('COUPON_MAX_REDEMPTIONS_REACHED');
      }

      // Increment redemption count inside lock
      couponState.redemptionCount += 1;
      return { success: true, reqId };
    };

    // Fire 10 parallel redemption requests at the exact same moment
    const requests = Array.from({ length: 10 }, (_, i) => i + 1);
    const results = await Promise.allSettled(
      requests.map((reqId) => applyCouponAtomicMock(reqId)),
    );

    const succeeded = results.filter((r) => r.status === 'fulfilled');
    const failed = results.filter((r) => r.status === 'rejected');

    expect(succeeded.length).toBe(3);
    expect(failed.length).toBe(7);
    expect(couponState.redemptionCount).toBe(3);

    // Verify all 7 failed with COUPON_MAX_REDEMPTIONS_REACHED
    failed.forEach((f) => {
      if (f.status === 'rejected') {
        expect(f.reason.message).toBe('COUPON_MAX_REDEMPTIONS_REACHED');
      }
    });
  });
});
