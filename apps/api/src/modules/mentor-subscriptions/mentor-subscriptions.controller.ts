import { Controller, Post, Body, Req, UseGuards } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { MentorSubscriptionsService } from './mentor-subscriptions.service';
import { CreateSubscriptionCheckoutDto } from './dto/create-subscription-checkout.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('mentor-subscriptions')
@Controller('mentor-subscriptions')
export class MentorSubscriptionsController {
  constructor(private readonly service: MentorSubscriptionsService) {}

  @Post('checkout')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Initialize checkout for a mentor Premium or Pro subscription' })
  async checkout(
    @Req() req: any,
    @Body() dto: CreateSubscriptionCheckoutDto,
  ) {
    return this.service.createCheckout(req.user.sub, dto);
  }

  @Post('current')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get the calling mentor\'s active subscription and program limits' })
  async current(@Req() req: any) {
    const [subscription, programLimit] = await Promise.all([
      this.service.getActiveSubscription(req.user.sub),
      this.service.canCreateProgram(req.user.sub),
    ]);
    return { subscription, programLimit };
  }
}
