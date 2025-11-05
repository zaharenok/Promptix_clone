const aiService = require('../services/aiService');
const usageService = require('../services/usageService');
const Prompt = require('../models/Prompt');
const Joi = require('joi');

const executeSchema = Joi.object({
  promptId: Joi.string().required(),
  selectedText: Joi.string().required(),
  provider: Joi.string().valid('openai', 'grok', 'deepseek', 'auto'),
  model: Joi.string().allow(null, ''),
  useOwnApiKey: Joi.boolean(),
  apiKey: Joi.string().allow(null, ''),
});

class ExecuteController {
  async execute(req, res) {
    try {
      const { error } = executeSchema.validate(req.body);
      if (error) {
        return res.status(400).json({ error: error.details[0].message });
      }

      const { promptId, selectedText, provider, model, useOwnApiKey, apiKey } = req.body;

      // Get prompt
      const prompt = await Prompt.findById(promptId);
      if (!prompt) {
        return res.status(404).json({ error: 'Prompt not found' });
      }

      let finalProvider = provider || 'auto';
      let finalApiKey = null;

      // Determine API key and provider
      if (useOwnApiKey) {
        // User provided their own API key
        if (!apiKey) {
          return res.status(400).json({ error: 'API key is required' });
        }
        finalApiKey = apiKey;
        finalProvider = provider === 'auto' ? 'openai' : provider;
      } else {
        // Use backend API keys - requires authentication
        if (!req.userId) {
          return res.status(401).json({ error: 'Authentication required' });
        }

        // Check user's daily limit
        const usage = await usageService.checkDailyLimit(req.userId, req.user.tier);
        if (usage.hasExceeded) {
          return res.status(429).json({
            error: 'Daily limit exceeded',
            limit: usage.limit,
            remaining: usage.remaining,
          });
        }

        // Check if user has own API keys stored
        const hasUserApiKeys = req.user.apiKeys.openai || req.user.apiKeys.grok || req.user.apiKeys.deepseek;

        if (hasUserApiKeys) {
          // Use user's stored API keys
          const availableProviders = {
            openai: req.user.apiKeys.openai,
            grok: req.user.apiKeys.grok,
            deepseek: req.user.apiKeys.deepseek,
          };

          if (provider === 'auto') {
            finalProvider = aiService.selectProvider(req.user.tier, availableProviders);
          } else {
            finalProvider = provider;
          }

          finalApiKey = availableProviders[finalProvider];

          if (!finalApiKey) {
            return res.status(400).json({ error: `No API key configured for ${finalProvider}` });
          }
        } else {
          // Use backend API keys
          const backendKeys = {
            openai: process.env.OPENAI_API_KEY,
            grok: process.env.GROK_API_KEY,
            deepseek: process.env.DEEPSEEK_API_KEY,
          };

          if (provider === 'auto') {
            finalProvider = aiService.selectProvider(req.user.tier, backendKeys);
          } else {
            finalProvider = provider;
          }

          finalApiKey = backendKeys[finalProvider];

          if (!finalApiKey) {
            return res.status(503).json({ error: 'AI service temporarily unavailable' });
          }
        }
      }

      // Execute prompt
      const result = await aiService.executePrompt(
        finalProvider,
        finalApiKey,
        prompt.template,
        selectedText,
        model
      );

      // Record usage if authenticated and not using own API key
      if (req.userId && !useOwnApiKey) {
        await usageService.recordUsage(
          req.userId,
          finalProvider,
          result.model,
          result.tokensUsed
        );
      }

      res.json({
        success: true,
        result: result.result,
        provider: finalProvider,
        model: result.model,
      });

    } catch (error) {
      console.error('Execute error:', error);
      res.status(500).json({ error: error.message || 'Failed to execute prompt' });
    }
  }

  async getUsageStats(req, res) {
    try {
      if (!req.userId) {
        return res.status(401).json({ error: 'Authentication required' });
      }

      const usage = await usageService.checkDailyLimit(req.userId, req.user.tier);

      const thirtyDaysAgo = new Date();
      thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

      const stats = await usageService.getUsageStats(
        req.userId,
        thirtyDaysAgo,
        new Date()
      );

      res.json({
        daily: {
          limit: usage.limit,
          used: usage.currentUsage,
          remaining: usage.remaining,
        },
        history: stats,
      });
    } catch (error) {
      console.error('Get usage stats error:', error);
      res.status(500).json({ error: 'Server error' });
    }
  }
}

module.exports = new ExecuteController();
