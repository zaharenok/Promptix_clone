const Prompt = require('../models/Prompt');
const Joi = require('joi');

const promptSchema = Joi.object({
  name: Joi.string().required(),
  description: Joi.string().allow(''),
  template: Joi.string().required(),
  hotkey: Joi.string().allow(null, ''),
  category: Joi.string().valid('translation', 'grammar', 'improvement', 'custom', 'summarization', 'other'),
});

class PromptController {
  async createPrompt(req, res) {
    try {
      const { error } = promptSchema.validate(req.body);
      if (error) {
        return res.status(400).json({ error: error.details[0].message });
      }

      const prompt = new Prompt({
        ...req.body,
        userId: req.userId,
      });

      await prompt.save();

      res.status(201).json({
        message: 'Prompt created successfully',
        prompt,
      });
    } catch (error) {
      console.error('Create prompt error:', error);
      res.status(500).json({ error: 'Server error' });
    }
  }

  async getPrompts(req, res) {
    try {
      // Get user prompts and system prompts
      const prompts = await Prompt.find({
        $or: [
          { userId: req.userId },
          { isSystem: true },
        ],
      }).sort({ createdAt: -1 });

      res.json({ prompts });
    } catch (error) {
      console.error('Get prompts error:', error);
      res.status(500).json({ error: 'Server error' });
    }
  }

  async getPrompt(req, res) {
    try {
      const prompt = await Prompt.findOne({
        _id: req.params.id,
        $or: [
          { userId: req.userId },
          { isSystem: true },
        ],
      });

      if (!prompt) {
        return res.status(404).json({ error: 'Prompt not found' });
      }

      res.json({ prompt });
    } catch (error) {
      console.error('Get prompt error:', error);
      res.status(500).json({ error: 'Server error' });
    }
  }

  async updatePrompt(req, res) {
    try {
      const { error } = promptSchema.validate(req.body);
      if (error) {
        return res.status(400).json({ error: error.details[0].message });
      }

      const prompt = await Prompt.findOneAndUpdate(
        {
          _id: req.params.id,
          userId: req.userId,
        },
        req.body,
        { new: true }
      );

      if (!prompt) {
        return res.status(404).json({ error: 'Prompt not found' });
      }

      res.json({
        message: 'Prompt updated successfully',
        prompt,
      });
    } catch (error) {
      console.error('Update prompt error:', error);
      res.status(500).json({ error: 'Server error' });
    }
  }

  async deletePrompt(req, res) {
    try {
      const prompt = await Prompt.findOneAndDelete({
        _id: req.params.id,
        userId: req.userId,
      });

      if (!prompt) {
        return res.status(404).json({ error: 'Prompt not found' });
      }

      res.json({ message: 'Prompt deleted successfully' });
    } catch (error) {
      console.error('Delete prompt error:', error);
      res.status(500).json({ error: 'Server error' });
    }
  }

  async importPrompts(req, res) {
    try {
      const { prompts } = req.body;

      if (!Array.isArray(prompts)) {
        return res.status(400).json({ error: 'Invalid prompts format' });
      }

      const importedPrompts = [];
      for (const promptData of prompts) {
        const prompt = new Prompt({
          ...promptData,
          userId: req.userId,
          isSystem: false,
        });
        await prompt.save();
        importedPrompts.push(prompt);
      }

      res.json({
        message: 'Prompts imported successfully',
        count: importedPrompts.length,
        prompts: importedPrompts,
      });
    } catch (error) {
      console.error('Import prompts error:', error);
      res.status(500).json({ error: 'Server error' });
    }
  }

  async exportPrompts(req, res) {
    try {
      const prompts = await Prompt.find({
        userId: req.userId,
      }).select('-_id -userId -__v -createdAt -updatedAt');

      res.json({ prompts });
    } catch (error) {
      console.error('Export prompts error:', error);
      res.status(500).json({ error: 'Server error' });
    }
  }
}

module.exports = new PromptController();
