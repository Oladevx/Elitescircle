import { Controller, Get, Param } from '@nestjs/common';
import { ProgramsService } from './programs.service';

@Controller('api/v1/programs')
export class ProgramsController {
  constructor(private readonly programsService: ProgramsService) {}

  @Get(':id/capacity-check')
  async checkCapacity(@Param('id') programId: string) {
    return this.programsService.validateProgramCapacity(programId);
  }
}
