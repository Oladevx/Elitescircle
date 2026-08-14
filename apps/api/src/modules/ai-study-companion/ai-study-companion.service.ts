import { Injectable, NotFoundException } from '@nestjs/common';
import { GenerateStudyMaterialsDto } from './dto/generate-study-materials.dto';

@Injectable()
export class AiStudyCompanionService {
  private materialsCacheMap: Map<string, any> = new Map();
  private auditLogs: any[] = [];

  async getLessonStudyMaterials(lessonId: string) {
    const materials = this.materialsCacheMap.get(lessonId);
    if (!materials) {
      throw new NotFoundException('No study materials have been generated for this lesson yet.');
    }

    return materials;
  }

  async generateAndCacheMaterials(dto: GenerateStudyMaterialsDto) {
    const materials = {
      id: `mat-${Date.now()}`,
      lessonId: dto.lessonId,
      mentorId: dto.mentorId,
      summaryText: `Executive Summary for ${dto.lessonTitle}:\n• ${dto.lessonContent.substring(0, 120)}...\n• Focus on core principles, actionable steps, and spiritual growth.`,
      flashcards: [
        {
          id: `fc-${Date.now()}-1`,
          front: `What is the key concept of ${dto.lessonTitle}?`,
          back: dto.lessonContent.substring(0, 80),
        },
        {
          id: `fc-${Date.now()}-2`,
          front: 'How do you apply this lesson in practice?',
          back: 'By integrating biblical stewardship and daily reflection.',
        },
      ],
      quizQuestions: [
        {
          id: `qq-${Date.now()}-1`,
          question: `What is the main theme of ${dto.lessonTitle}?`,
          options: ['Servant Stewardship', 'Secular Profit', 'Isolation', 'None of the above'],
          correctIndex: 0,
          explanation: 'The curriculum emphasizes servant stewardship as the primary focus.',
        },
      ],
      createdAt: new Date().toISOString(),
      cachedAtPublishTime: true,
    };

    this.materialsCacheMap.set(dto.lessonId, materials);

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: dto.mentorId,
      action: 'PREGENERATE_LESSON_STUDY_MATERIALS_PUBLISH',
      targetType: 'lesson_study_materials',
      targetId: materials.id,
      metadata: { lessonId: dto.lessonId, flashcardCount: materials.flashcards.length },
      createdAt: new Date().toISOString(),
    });

    return materials;
  }
}
