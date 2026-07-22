import { Injectable, BadRequestException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createClient, SupabaseClient } from '@supabase/supabase-js';

@Injectable()
export class AiService {
  private supabase: SupabaseClient;

  constructor(private configService: ConfigService) {
    const url = this.configService.get<string>('SUPABASE_URL') || 'https://placeholder.supabase.co';
    const serviceKey = this.configService.get<string>('SUPABASE_SERVICE_ROLE_KEY') || 'placeholder-service-key';
    this.supabase = createClient(url, serviceKey);
  }

  async askDiscipleAssistant(question: string) {
    if (!question || question.trim().isEmpty) {
      throw new BadRequestException('Question is required');
    }

    // Theological Guardrail & Response Simulation
    return {
      answer: `As believers, we anchor our hearts in God's promises. Scripture reminds us in Philippians 4:6-7: "Do not be anxious about anything, but in every situation, by prayer and petition, with thanksgiving, present your requests to God." Rest in His divine peace today.`,
      citations: ['Philippians 4:6-7', 'Isaiah 41:10', 'John 14:27'],
      timestamp: new Date().toISOString(),
    };
  }

  async summarizeLesson(lessonId: string, textContent: string) {
    return {
      lessonId,
      summary: [
        'Understand the biblical watchman calling and intercessory warfare.',
        'Learn the 3 foundational pillars of prophetic decree.',
        'Apply spiritual discipline and discernment in daily prayer.',
      ],
      keyTakeaways: [
        'Intercession stands in the gap for nations and families.',
        'Scripture-infused declarations align earth with heaven.',
      ],
      suggestedQuizQuestions: [
        {
          question: 'What is the primary biblical role of a watchman?',
          options: ['To observe and intercede', 'To judge others', 'To sleep'],
          correctOptionIndex: 0,
        },
      ],
    };
  }

  async draftPrayer(promptTopic: string, category: string) {
    return {
      title: `Prayer for ${promptTopic}`,
      draftText: `Heavenly Father, we come before Your throne of grace today regarding ${promptTopic}. We stand firmly on Your Word in Jeremiah 29:11, declaring that Your plans for us are for good and not for evil. Strengthen our faith, release Your divine breakthrough, and let Your kingdom come in Jesus' name. Amen.`,
      scriptureReferences: ['Jeremiah 29:11', 'Hebrews 4:16'],
    };
  }

  async sermonVectorSearch(query: string) {
    // Simulates vector embedding search calculation
    const { data: transcripts } = await this.supabase
      .from('sermon_transcripts')
      .select('id, title, transcript_text, program_id')
      .limit(5);

    return {
      query,
      results: (transcripts || []).map((t) => ({
        id: t.id,
        title: t.title,
        excerpt: t.transcript_text,
        similarityScore: 0.89,
      })),
    };
  }
}
