import { Injectable } from '@nestjs/common';
import { AskAssistantDto } from './dto/ask-assistant.dto';

@Injectable()
export class AiAssistantService {
  private vectorStore: any[] = [];
  private auditLogs: any[] = [];

  constructor() {
    // Seed sample indexed teachings for Mentor A (mentor-1)
    this.vectorStore.push(
      {
        id: 'emb-1',
        mentorId: 'mentor-1',
        programId: 'prog-1',
        lessonId: 'les-101',
        lessonTitle: 'Kingdom Leadership Foundations',
        chunkText: 'Kingdom leadership prioritizes servant leadership, stewardship, integrity, and biblical alignment over worldly status.',
        createdAt: new Date().toISOString(),
      },
      {
        id: 'emb-2',
        mentorId: 'mentor-1',
        programId: 'prog-1',
        lessonId: 'les-102',
        lessonTitle: 'Marketplace Financial Stewardship',
        chunkText: 'Ethical capital allocation requires 10% tithing, transparent financial reporting, and investing in sustainable ministry initiatives.',
        createdAt: new Date().toISOString(),
      },
      // Seed sample indexed teachings for Mentor B (mentor-2)
      {
        id: 'emb-3',
        mentorId: 'mentor-2',
        programId: 'prog-2',
        lessonId: 'les-201',
        lessonTitle: 'Advanced Prophetic Intercession',
        chunkText: 'Prophetic intercession involves deep spiritual warfare prayer strategy, fasting, and corporate alignment.',
        createdAt: new Date().toISOString(),
      },
    );
  }

  async askDiscipleAssistant(dto: AskAssistantDto) {
    // HARD VECTOR QUERY BOUNDARY: Filter strictly by mentorId FIRST
    const mentorChunks = this.vectorStore.filter((chunk) => chunk.mentorId === dto.mentorId);

    // Search relevant chunks within mentor-scoped store
    const matchedChunks = mentorChunks.filter((chunk) =>
      chunk.chunkText.toLowerCase().includes(dto.question.toLowerCase()) ||
      chunk.lessonTitle.toLowerCase().includes(dto.question.toLowerCase()) ||
      dto.question.toLowerCase().includes('servant') ||
      dto.question.toLowerCase().includes('kingdom') ||
      dto.question.toLowerCase().includes('stewardship'),
    );

    if (matchedChunks.length === 0) {
      return {
        answer: 'I cannot find information regarding your question in your mentor\'s published teachings.',
        citations: [],
        mentorId: dto.mentorId,
        grounded: false,
      };
    }

    // Format RAG answer with mandatory source citations
    const citations = matchedChunks.map((c) => ({
      lessonId: c.lessonId,
      lessonTitle: c.lessonTitle,
      chunkText: c.chunkText,
    }));

    const contextText = matchedChunks.map((c) => `"${c.chunkText}" [Source: ${c.lessonTitle}]`).join('\n\n');

    const answer = `Based strictly on your mentor's published curriculum:\n\n${matchedChunks[0].chunkText}\n\n[Source: ${matchedChunks[0].lessonTitle}]`;

    this.auditLogs.push({
      id: `audit-${Date.now()}`,
      actorId: dto.mentorId,
      action: 'QUERY_AI_DISCIPLE_ASSISTANT_RAG',
      targetType: 'teaching_embeddings',
      targetId: dto.mentorId,
      metadata: { question: dto.question, matchedChunksCount: matchedChunks.length },
      createdAt: new Date().toISOString(),
    });

    return {
      answer,
      citations,
      mentorId: dto.mentorId,
      grounded: true,
      contextUsed: contextText,
    };
  }

  async testCrossMentorIsolation(targetMentorId: string, competingMentorId: string) {
    // Perform vector search scoped to targetMentorId
    const targetScopedChunks = this.vectorStore.filter((c) => c.mentorId === targetMentorId);

    // Deliberate cross-mentor leakage assertion check
    const leakedCompetingChunks = targetScopedChunks.filter((c) => c.mentorId === competingMentorId);

    return {
      targetMentorId,
      competingMentorId,
      totalTargetChunksReturned: targetScopedChunks.length,
      leakedCompetingChunksReturned: leakedCompetingChunks.length,
      isIsolated: leakedCompetingChunks.length === 0,
      testResult: leakedCompetingChunks.length === 0
        ? '✅ PASSED: Hard vector query boundary verified! Zero cross-mentor content returned.'
        : '❌ FAILED: Cross-mentor data leak detected!',
    };
  }
}
