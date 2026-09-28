import { Injectable } from '@nestjs/common';

@Injectable()
export class AccessibilityService {
  // TODO: wire real WCAG audit pipeline (axe-core / lighthouse) and compute
  // scores from latest scan results. Until then report not_implemented.
  async getAccessibilityHealth() {
    return {
      status: 'not_implemented',
      message: 'Accessibility audit pipeline not yet integrated.',
      wcagScore: null,
      contrastRatioAverage: null,
      screenReaderCoverage: null,
      keyboardNavigation: null,
      walkthroughStatus: null,
      auditedCriteria: [],
      timestamp: new Date().toISOString(),
    };
  }

  async getWalkthroughResults() {
    // TODO: implement real screen-reader walkthrough harness; no canned pass-through.
    return {
      status: 'not_implemented',
      message: 'Screen-reader walkthrough harness not yet implemented.',
      flowName: 'Core Program Enrollment & Payment Walkthrough',
      testedWithScreenReader: false,
      deadEndsEncountered: null,
      steps: [],
    };
  }
}
