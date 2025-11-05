const mongoose = require('mongoose');

const usageSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
    index: true,
  },
  date: {
    type: Date,
    required: true,
    index: true,
  },
  count: {
    type: Number,
    default: 0,
  },
  provider: {
    type: String,
    enum: ['openai', 'grok', 'deepseek', 'user_api'],
    required: true,
  },
  model: {
    type: String,
    required: true,
  },
  tokensUsed: {
    type: Number,
    default: 0,
  },
});

// Compound index for efficient queries
usageSchema.index({ userId: 1, date: 1 });

module.exports = mongoose.model('Usage', usageSchema);
