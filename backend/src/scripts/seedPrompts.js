// Script to seed default system prompts
require('dotenv').config();
const mongoose = require('mongoose');
const Prompt = require('../models/Prompt');

const systemPrompts = [
  {
    name: 'Translate to English',
    description: 'Translate selected text to English',
    template: 'Translate the following text to English:\n\n{selected_text}',
    category: 'translation',
    isSystem: true,
  },
  {
    name: 'Translate to Russian',
    description: 'Translate selected text to Russian',
    template: 'Translate the following text to Russian:\n\n{selected_text}',
    category: 'translation',
    isSystem: true,
  },
  {
    name: 'Fix Grammar',
    description: 'Fix grammar and spelling errors',
    template: 'Fix all grammar and spelling errors in the following text. Return only the corrected text without any explanations:\n\n{selected_text}',
    category: 'grammar',
    isSystem: true,
  },
  {
    name: 'Improve Writing',
    description: 'Improve and enhance the text',
    template: 'Improve and enhance the following text to make it more clear, concise, and professional. Return only the improved text:\n\n{selected_text}',
    category: 'improvement',
    isSystem: true,
  },
  {
    name: 'Make Shorter',
    description: 'Make text more concise',
    template: 'Make the following text shorter and more concise while preserving the main meaning:\n\n{selected_text}',
    category: 'improvement',
    isSystem: true,
  },
  {
    name: 'Make Longer',
    description: 'Expand and elaborate the text',
    template: 'Expand and elaborate on the following text with more details and examples:\n\n{selected_text}',
    category: 'improvement',
    isSystem: true,
  },
  {
    name: 'Summarize',
    description: 'Create a brief summary',
    template: 'Summarize the following text in 2-3 sentences:\n\n{selected_text}',
    category: 'summarization',
    isSystem: true,
  },
  {
    name: 'Explain Like I\'m 5',
    description: 'Simplify complex text',
    template: 'Explain the following text in simple terms as if explaining to a 5-year-old:\n\n{selected_text}',
    category: 'other',
    isSystem: true,
  },
  {
    name: 'Find Action Items',
    description: 'Extract action items from text',
    template: 'Extract all action items from the following text and list them as bullet points:\n\n{selected_text}',
    category: 'other',
    isSystem: true,
  },
  {
    name: 'Professional Tone',
    description: 'Convert to professional tone',
    template: 'Rewrite the following text in a professional business tone:\n\n{selected_text}',
    category: 'improvement',
    isSystem: true,
  },
  {
    name: 'Casual Tone',
    description: 'Convert to casual tone',
    template: 'Rewrite the following text in a casual, friendly tone:\n\n{selected_text}',
    category: 'improvement',
    isSystem: true,
  },
];

async function seedPrompts() {
  try {
    await mongoose.connect(process.env.MONGODB_URI);
    console.log('Connected to MongoDB');

    // Remove existing system prompts
    await Prompt.deleteMany({ isSystem: true });
    console.log('Removed existing system prompts');

    // Insert new system prompts
    await Prompt.insertMany(systemPrompts);
    console.log(`Inserted ${systemPrompts.length} system prompts`);

    await mongoose.disconnect();
    console.log('Disconnected from MongoDB');
  } catch (error) {
    console.error('Error seeding prompts:', error);
    process.exit(1);
  }
}

seedPrompts();
