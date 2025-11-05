const axios = require('axios');

class AIService {
  constructor() {
    this.providers = {
      openai: {
        endpoint: 'https://api.openai.com/v1/chat/completions',
        models: ['gpt-4-turbo-preview', 'gpt-4', 'gpt-3.5-turbo'],
        defaultModel: 'gpt-3.5-turbo',
      },
      grok: {
        endpoint: 'https://api.x.ai/v1/chat/completions',
        models: ['grok-beta'],
        defaultModel: 'grok-beta',
      },
      deepseek: {
        endpoint: 'https://api.deepseek.com/v1/chat/completions',
        models: ['deepseek-chat', 'deepseek-coder'],
        defaultModel: 'deepseek-chat',
      },
    };
  }

  /**
   * Execute a prompt with the specified provider
   */
  async executePrompt(provider, apiKey, prompt, selectedText, model = null) {
    const providerConfig = this.providers[provider];
    if (!providerConfig) {
      throw new Error(`Unknown provider: ${provider}`);
    }

    const modelToUse = model || providerConfig.defaultModel;
    const fullPrompt = prompt.replace('{selected_text}', selectedText);

    try {
      const response = await axios.post(
        providerConfig.endpoint,
        {
          model: modelToUse,
          messages: [
            {
              role: 'user',
              content: fullPrompt,
            },
          ],
          temperature: 0.7,
          max_tokens: 2000,
        },
        {
          headers: {
            'Authorization': `Bearer ${apiKey}`,
            'Content-Type': 'application/json',
          },
          timeout: 30000,
        }
      );

      return {
        success: true,
        result: response.data.choices[0].message.content,
        tokensUsed: response.data.usage?.total_tokens || 0,
        model: modelToUse,
      };
    } catch (error) {
      console.error(`AI Service Error (${provider}):`, error.response?.data || error.message);
      throw new Error(error.response?.data?.error?.message || 'Failed to execute prompt');
    }
  }

  /**
   * Select the best available provider automatically
   */
  selectProvider(userTier, availableProviders) {
    // For free tier, use any available provider
    // For pro tier, prefer OpenAI
    const providerPriority = userTier === 'pro'
      ? ['openai', 'grok', 'deepseek']
      : ['deepseek', 'grok', 'openai'];

    for (const provider of providerPriority) {
      if (availableProviders[provider]) {
        return provider;
      }
    }

    return null;
  }

  /**
   * Get available models for a provider
   */
  getAvailableModels(provider) {
    return this.providers[provider]?.models || [];
  }
}

module.exports = new AIService();
