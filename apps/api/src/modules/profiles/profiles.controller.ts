import {
  Controller,
  Patch,
  Post,
  Get,
  Delete,
  Body,
  Param,
  UseGuards,
  Req,
} from '@nestjs/common';
import { ApiTags, ApiOperation, ApiBearerAuth } from '@nestjs/swagger';
import { ProfilesService } from './profiles.service';
import {
  UpdateMentorProfileDto,
  SubmitVerificationDto,
  UpdateStudentProfileDto,
} from './dto/update-mentor-profile.dto';
import { SupabaseJwtGuard } from '../auth/guards/supabase-jwt.guard';

@ApiTags('profiles')
@Controller('profiles')
export class ProfilesController {
  constructor(private readonly profilesService: ProfilesService) {}

  @Patch('mentor')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update mentor profile details' })
  async updateMentorProfile(
    @Req() req: any,
    @Body() dto: UpdateMentorProfileDto,
  ) {
    return this.profilesService.updateMentorProfile(req.user.sub, dto);
  }

  @Post('mentor/verification')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Submit references/credentials for mentor verification' })
  async submitVerification(
    @Req() req: any,
    @Body() dto: SubmitVerificationDto,
  ) {
    return this.profilesService.submitVerification(req.user.sub, dto);
  }

  @Patch('student')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update student profile details' })
  async updateStudentProfile(
    @Req() req: any,
    @Body() dto: UpdateStudentProfileDto,
  ) {
    return this.profilesService.updateStudentProfile(req.user.sub, dto);
  }

  @Get('mentor/:idOrSlug')
  @ApiOperation({ summary: 'Get verified public mentor profile (Unauthenticated)' })
  async getPublicMentorProfile(@Param('idOrSlug') idOrSlug: string) {
    return this.profilesService.getPublicMentorProfile(idOrSlug);
  }

  @Delete('me')
  @UseGuards(SupabaseJwtGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Delete own account (safeguarded against active programs)' })
  async deleteAccount(@Req() req: any) {
    return this.profilesService.deleteAccount(req.user.sub);
  }
}
