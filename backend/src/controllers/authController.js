const User = require('../models/User');
const jwt = require('jsonwebtoken');
const Joi = require('joi');

const registerSchema = Joi.object({
  email: Joi.string().email().required(),
  password: Joi.string().min(6).required(),
});

const loginSchema = Joi.object({
  email: Joi.string().email().required(),
  password: Joi.string().required(),
});

class AuthController {
  async register(req, res) {
    try {
      const { error } = registerSchema.validate(req.body);
      if (error) {
        return res.status(400).json({ error: error.details[0].message });
      }

      const { email, password } = req.body;

      // Check if user exists
      const existingUser = await User.findOne({ email });
      if (existingUser) {
        return res.status(400).json({ error: 'User already exists' });
      }

      // Create new user
      const user = new User({ email, password });
      await user.save();

      // Generate token
      const token = jwt.sign(
        { userId: user._id },
        process.env.JWT_SECRET,
        { expiresIn: process.env.JWT_EXPIRES_IN }
      );

      res.status(201).json({
        message: 'User registered successfully',
        token,
        user: {
          id: user._id,
          email: user.email,
          tier: user.tier,
        },
      });
    } catch (error) {
      console.error('Register error:', error);
      res.status(500).json({ error: 'Server error' });
    }
  }

  async login(req, res) {
    try {
      const { error } = loginSchema.validate(req.body);
      if (error) {
        return res.status(400).json({ error: error.details[0].message });
      }

      const { email, password } = req.body;

      // Find user
      const user = await User.findOne({ email });
      if (!user) {
        return res.status(401).json({ error: 'Invalid credentials' });
      }

      // Check password
      const isPasswordValid = await user.comparePassword(password);
      if (!isPasswordValid) {
        return res.status(401).json({ error: 'Invalid credentials' });
      }

      // Update last login
      user.lastLogin = Date.now();
      await user.save();

      // Generate token
      const token = jwt.sign(
        { userId: user._id },
        process.env.JWT_SECRET,
        { expiresIn: process.env.JWT_EXPIRES_IN }
      );

      res.json({
        message: 'Login successful',
        token,
        user: {
          id: user._id,
          email: user.email,
          tier: user.tier,
        },
      });
    } catch (error) {
      console.error('Login error:', error);
      res.status(500).json({ error: 'Server error' });
    }
  }

  async getProfile(req, res) {
    try {
      res.json({
        user: {
          id: req.user._id,
          email: req.user.email,
          tier: req.user.tier,
          preferences: req.user.preferences,
          hasApiKeys: {
            openai: !!req.user.apiKeys.openai,
            grok: !!req.user.apiKeys.grok,
            deepseek: !!req.user.apiKeys.deepseek,
          },
        },
      });
    } catch (error) {
      console.error('Get profile error:', error);
      res.status(500).json({ error: 'Server error' });
    }
  }

  async updateApiKeys(req, res) {
    try {
      const { openai, grok, deepseek } = req.body;

      if (openai !== undefined) req.user.apiKeys.openai = openai || null;
      if (grok !== undefined) req.user.apiKeys.grok = grok || null;
      if (deepseek !== undefined) req.user.apiKeys.deepseek = deepseek || null;

      await req.user.save();

      res.json({ message: 'API keys updated successfully' });
    } catch (error) {
      console.error('Update API keys error:', error);
      res.status(500).json({ error: 'Server error' });
    }
  }

  async updatePreferences(req, res) {
    try {
      const { defaultModel, selectedProvider } = req.body;

      if (defaultModel) req.user.preferences.defaultModel = defaultModel;
      if (selectedProvider) req.user.preferences.selectedProvider = selectedProvider;

      await req.user.save();

      res.json({ message: 'Preferences updated successfully' });
    } catch (error) {
      console.error('Update preferences error:', error);
      res.status(500).json({ error: 'Server error' });
    }
  }
}

module.exports = new AuthController();
