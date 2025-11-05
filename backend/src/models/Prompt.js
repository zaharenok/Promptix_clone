const mongoose = require('mongoose');

const promptSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: false, // Can be null for default/system prompts
  },
  name: {
    type: String,
    required: true,
    trim: true,
  },
  description: {
    type: String,
    trim: true,
  },
  template: {
    type: String,
    required: true,
  },
  hotkey: {
    type: String,
    default: null,
  },
  isSystem: {
    type: Boolean,
    default: false,
  },
  category: {
    type: String,
    enum: ['translation', 'grammar', 'improvement', 'custom', 'summarization', 'other'],
    default: 'custom',
  },
  createdAt: {
    type: Date,
    default: Date.now,
  },
  updatedAt: {
    type: Date,
    default: Date.now,
  },
});

promptSchema.pre('save', function(next) {
  this.updatedAt = Date.now();
  next();
});

module.exports = mongoose.model('Prompt', promptSchema);
