import { Injectable, NotFoundException } from '@nestjs/common';
import { GenerateStudyMaterialsDto } from './dto/generate-study-materials.dto';

@Injectable()
export class AiStudyCompanionService {
  private materialsCacheMap: Map<string, any> = new Map();
  private auditLogs: any[] = [];

  constructor() {
    // Seed pre-generated study materials for les-101
    this.materialsCacheMap.set('les-101', {
      id: 'mat-101',
      lessonId: 'les-101',
      mentorId: 'mentor-1',
      summaryText:
        'Key Takeaways:\n• Kingdom leadership prioritizes servant hearts over hierarchical authority.\n• Stewardship requires financial transparency and ethical capital allocation.\n• Integrity is the cornerstone of sustainable marketplace ministry.',
      flashcards: [
        {
          id: 'fc-1',
          front: 'What is the primary foundation of Kingdom Leadership?',
          back: 'Servant leadership, humility, and biblical stewardship.',
        },
        {
          id: 'fc-2',
          front: 'How is financial stewardship defined in this curriculum?',
          back: '10% tithing, transparent reporting, and investing in sustainable ministry.',
        },
        {
          id: 'fc-3',
          front: 'What distinguishes Kingdom leadership from secular management?',
          back: 'Focus on eternal impact, spiritual alignment, and servant hearts.',
        },
      ],
      quizQuestions: [
        {
          id: 'qq-1',
          question: 'Which principle is essential for Kingdom financial stewardship?',
          options: ['Maximizing short-term profit', '10% tithing & transparent reporting', 'Speculative trading', 'Unregulated debt'],
          correctIndex: 1,
          explanation: 'Lesson 1.2 emphasizes 10% tithing and transparent financial reporting as core stewardship pillars.',
        },
        {
          id: 'qq-2',
          question: 'What is the core metric of success in Kingdom leadership?',
          options: ['Corporate title', 'Spiritual alignment & servant leadership', 'Net worth', 'Follower count'],
          correctIndex: 1,
          explanation: 'Servant leadership and spiritual alignment are the primary measures of Kingdom leadership success.',
        },
      ],
      createdAt: new Date().toISOString(),
    });
  }

  async getLessonStudyMaterials(lessonId: string) {
    let materials = this.materialsCacheMap.get(lessonId);
    if (!materials) {
      // Fallback: Generate and cache if missing
      materials = await this.generateAndCacheMaterials({
        lessonId,
        mentorId: 'mentor-1',
        lessonTitle: 'Kingdom Leadership Foundations',
        lessonContent: 'Kingdom leadership prioritizes servant leadership and stewardship...',
      });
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
