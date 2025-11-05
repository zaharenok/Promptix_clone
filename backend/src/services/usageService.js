const Usage = require('../models/Usage');

class UsageService {
  /**
   * Check if user has exceeded daily limit
   */
  async checkDailyLimit(userId, tier) {
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const usage = await Usage.aggregate([
      {
        $match: {
          userId: userId,
          date: { $gte: today },
        },
      },
      {
        $group: {
          _id: '$userId',
          totalCount: { $sum: '$count' },
        },
      },
    ]);

    const currentUsage = usage.length > 0 ? usage[0].totalCount : 0;
    const limit = tier === 'pro'
      ? parseInt(process.env.PRO_TIER_DAILY_LIMIT)
      : parseInt(process.env.FREE_TIER_DAILY_LIMIT);

    return {
      hasExceeded: currentUsage >= limit,
      currentUsage,
      limit,
      remaining: Math.max(0, limit - currentUsage),
    };
  }

  /**
   * Record usage
   */
  async recordUsage(userId, provider, model, tokensUsed = 0) {
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    await Usage.findOneAndUpdate(
      {
        userId,
        date: today,
        provider,
        model,
      },
      {
        $inc: { count: 1, tokensUsed },
      },
      {
        upsert: true,
        new: true,
      }
    );
  }

  /**
   * Get usage statistics for a user
   */
  async getUsageStats(userId, startDate, endDate) {
    const stats = await Usage.aggregate([
      {
        $match: {
          userId: userId,
          date: { $gte: startDate, $lte: endDate },
        },
      },
      {
        $group: {
          _id: {
            date: '$date',
            provider: '$provider',
          },
          count: { $sum: '$count' },
          tokensUsed: { $sum: '$tokensUsed' },
        },
      },
      {
        $sort: { '_id.date': -1 },
      },
    ]);

    return stats;
  }
}

module.exports = new UsageService();
