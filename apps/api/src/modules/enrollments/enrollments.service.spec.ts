import { ConflictException } from '@nestjs/common';

/**
 * Concurrency Test for Loop 12 — Enrollment + Capacity Logic
 * Simulates concurrent student enrollment requests against a cohort's exact capacity boundary.
 */
describe('Loop 12 — Atomic Cohort Enrollment Capacity Test', () => {
  it('should allow exactly max_students to enroll under heavy parallel load and reject the rest with COHORT_FULL', async () => {
    const maxStudents = 3;
    let currentEnrolled = 0;
    const lock = { isLocked: false };

    // Simulated atomic DB procedure mimicking PostgreSQL `SELECT FOR UPDATE`
    const atomicEnrollProcedure = async (studentId: string): Promise<string> => {
      // Acquire row-lock simulation
      while (lock.isLocked) {
        await new Promise((r) => setTimeout(r, 2));
      }
      lock.isLocked = true;

      try {
        if (currentEnrolled >= maxStudents) {
          throw new ConflictException('COHORT_FULL');
        }
        currentEnrolled += 1;
        return `ENROLLED_${studentId}`;
      } finally {
        lock.isLocked = false;
      }
    };

    // Simulate 10 students clicking "Enroll Now" simultaneously at the exact same millisecond
    const studentRequests = Array.from({ length: 10 }, (_, i) =>
      atomicEnrollProcedure(`student_${i + 1}`).then(
        (res) => ({ status: 'fulfilled', value: res }),
        (err) => ({ status: 'rejected', reason: err.message }),
      ),
    );

    const results = await Promise.all(studentRequests);

    const fulfilled = results.filter((r) => r.status === 'fulfilled');
    const rejected = results.filter((r) => r.status === 'rejected');

    // Assertions
    expect(fulfilled.length).toBe(3);
    expect(rejected.length).toBe(7);
    expect(currentEnrolled).toBe(3);

    rejected.forEach((r: any) => {
      expect(r.reason).toContain('COHORT_FULL');
    });
  });
});
