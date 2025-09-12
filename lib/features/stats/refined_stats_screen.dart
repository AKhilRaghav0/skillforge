import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:lottie/lottie.dart';

import '../../providers/user_provider.dart';
import '../../theme/refined_theme.dart';
import '../../widgets/refined/refined_card.dart';
import '../../widgets/refined/refined_button.dart';

class RefinedStatsScreen extends StatelessWidget {
  const RefinedStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RefinedTheme.primaryDark,
      appBar: AppBar(
        backgroundColor: RefinedTheme.primaryDark,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: PhosphorIcon(PhosphorIcons.caretLeft()),
          style: IconButton.styleFrom(
            foregroundColor: RefinedTheme.textPrimary,
          ),
        ),
        title: Text(
          'Your Progress',
          style: RefinedTheme.title2,
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => _showShareDialog(context),
            icon: PhosphorIcon(PhosphorIcons.share()),
            style: IconButton.styleFrom(
              foregroundColor: RefinedTheme.textPrimary,
            ),
          ),
        ],
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Level Progress Card
                _buildLevelProgressCard(userProvider),
                
                const SizedBox(height: 24),
                
                // Quick Stats Grid
                _buildQuickStatsGrid(userProvider),
                
                const SizedBox(height: 24),
                
                // Assessment History
                _buildAssessmentHistory(userProvider),
                
                const SizedBox(height: 24),
                
                // Achievements Section
                _buildAchievementsSection(),
                
                const SizedBox(height: 24),
                
                // Learning Streak
                _buildLearningStreak(userProvider),
                
                const SizedBox(height: 24),
                
                // Action Buttons
                _buildActionButtons(context),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLevelProgressCard(UserProvider userProvider) {
    final int nextLevelXp = (userProvider.level + 1) * 100;
    final double progress = nextLevelXp == 0 ? 0 : (userProvider.xp / nextLevelXp).clamp(0.0, 1.0);
    final int xpToNextLevel = nextLevelXp - userProvider.xp;

    return RefinedCard(
      child: Column(
        children: [
          Row(
            children: [
              // Level Badge
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: RefinedTheme.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: RefinedTheme.accentShadow,
                ),
                child: Center(
                  child: Text(
                    '${userProvider.level}',
                    style: RefinedTheme.largeTitle.copyWith(
                      color: RefinedTheme.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level ${userProvider.level}',
                      style: RefinedTheme.title3,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${userProvider.xp} XP earned',
                      style: RefinedTheme.subhead,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Progress to Level ${userProvider.level + 1}',
                                style: RefinedTheme.caption,
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: progress,
                                backgroundColor: RefinedTheme.surfaceDark,
                                valueColor: AlwaysStoppedAnimation<Color>(RefinedTheme.accentBlue),
                                minHeight: 8,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$xpToNextLevel XP to go',
                                style: RefinedTheme.caption.copyWith(
                                  color: RefinedTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsGrid(UserProvider userProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Stats',
          style: RefinedTheme.title3,
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1.5,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildStatCard(
              'Assessments',
              '${userProvider.assessmentsTaken}',
              PhosphorIcons.chartBar(),
              RefinedTheme.accentBlue,
            ),
            _buildStatCard(
              'Best Score',
              '${userProvider.bestScore}%',
              PhosphorIcons.trophy(),
              RefinedTheme.accentGreen,
            ),
            _buildStatCard(
              'Last Score',
              '${userProvider.lastScore}%',
              PhosphorIcons.target(),
              RefinedTheme.accentPurple,
            ),
            _buildStatCard(
              'Total XP',
              '${userProvider.xp}',
              PhosphorIcons.star(),
              RefinedTheme.accentOrange,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return RefinedCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: PhosphorIcon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: RefinedTheme.title2.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: RefinedTheme.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentHistory(UserProvider userProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Assessments',
          style: RefinedTheme.title3,
        ),
        const SizedBox(height: 16),
        RefinedCard(
          child: Column(
            children: [
              _buildHistoryItem(
                'Web Backend - REST API',
                'Medium',
                '${userProvider.lastScore}%',
                '2 hours ago',
                userProvider.lastScore >= 80 ? RefinedTheme.accentGreen : RefinedTheme.accentOrange,
              ),
              const Divider(color: RefinedTheme.borderColor),
              _buildHistoryItem(
                'Data Structures',
                'Hard',
                '${userProvider.bestScore}%',
                '1 day ago',
                RefinedTheme.accentGreen,
              ),
              const Divider(color: RefinedTheme.borderColor),
              _buildHistoryItem(
                'JavaScript Fundamentals',
                'Easy',
                '75%',
                '3 days ago',
                RefinedTheme.accentOrange,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryItem(String title, String difficulty, String score, String time, Color scoreColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getDifficultyColor(difficulty).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _getDifficultyColor(difficulty)),
            ),
            child: Text(
              difficulty,
              style: RefinedTheme.caption.copyWith(
                color: _getDifficultyColor(difficulty),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: RefinedTheme.body,
                ),
                const SizedBox(height: 2),
                Text(
                  time,
                  style: RefinedTheme.caption.copyWith(
                    color: RefinedTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            score,
            style: RefinedTheme.title3.copyWith(
              color: scoreColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Achievements',
          style: RefinedTheme.title3,
        ),
        const SizedBox(height: 16),
        RefinedCard(
          child: Column(
            children: [
              _buildAchievementItem(
                'First Assessment',
                'Complete your first skill assessment',
                PhosphorIcons.star(),
                RefinedTheme.accentBlue,
                true,
              ),
              const Divider(color: RefinedTheme.borderColor),
              _buildAchievementItem(
                'High Scorer',
                'Score 90% or higher on any assessment',
                PhosphorIcons.trophy(),
                RefinedTheme.accentGreen,
                true,
              ),
              const Divider(color: RefinedTheme.borderColor),
              _buildAchievementItem(
                'Streak Master',
                'Complete 7 assessments in a row',
                PhosphorIcons.flame(),
                RefinedTheme.accentOrange,
                false,
              ),
              const Divider(color: RefinedTheme.borderColor),
              _buildAchievementItem(
                'Level 10',
                'Reach level 10',
                PhosphorIcons.crown(),
                RefinedTheme.accentPurple,
                false,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementItem(String title, String description, IconData icon, Color color, bool isUnlocked) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isUnlocked ? color.withOpacity(0.1) : RefinedTheme.surfaceDark,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isUnlocked ? color : RefinedTheme.borderColor,
              ),
            ),
            child: PhosphorIcon(
              icon,
              color: isUnlocked ? color : RefinedTheme.textMuted,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: RefinedTheme.body.copyWith(
                    color: isUnlocked ? RefinedTheme.textPrimary : RefinedTheme.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: RefinedTheme.caption.copyWith(
                    color: isUnlocked ? RefinedTheme.textSecondary : RefinedTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          if (isUnlocked)
            PhosphorIcon(
              PhosphorIcons.check(),
              color: RefinedTheme.accentGreen,
              size: 20,
            ),
        ],
      ),
    );
  }

  Widget _buildLearningStreak(UserProvider userProvider) {
    return RefinedCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: RefinedTheme.accentOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: PhosphorIcon(
                  PhosphorIcons.flame(),
                  color: RefinedTheme.accentOrange,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Learning Streak',
                      style: RefinedTheme.headline,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Keep the momentum going!',
                      style: RefinedTheme.subhead,
                    ),
                  ],
                ),
              ),
              Text(
                '3 days',
                style: RefinedTheme.title2.copyWith(
                  color: RefinedTheme.accentOrange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: 0.6, // 3/5 days
            backgroundColor: RefinedTheme.surfaceDark,
            valueColor: AlwaysStoppedAnimation<Color>(RefinedTheme.accentOrange),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(
            '2 more days to reach your goal!',
            style: RefinedTheme.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        RefinedButton(
          text: 'Take Assessment',
          style: RefinedButtonStyle.primary,
          size: RefinedButtonSize.large,
          onPressed: () {
            // Navigate to assessment
            Navigator.pop(context);
          },
          icon: PhosphorIcon(PhosphorIcons.star()),
        ),
        const SizedBox(height: 12),
        RefinedButton(
          text: 'Share Progress',
          style: RefinedButtonStyle.secondary,
          size: RefinedButtonSize.large,
          onPressed: () => _showShareDialog(context),
          icon: PhosphorIcon(PhosphorIcons.share()),
        ),
      ],
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return RefinedTheme.accentGreen;
      case 'medium':
        return RefinedTheme.accentOrange;
      case 'hard':
        return RefinedTheme.accentRed;
      default:
        return RefinedTheme.textMuted;
    }
  }

  void _showShareDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: RefinedTheme.surfaceDark,
        title: Text(
          'Share Your Progress',
          style: RefinedTheme.title3,
        ),
        content: Text(
          'Share your learning journey with friends and celebrate your achievements!',
          style: RefinedTheme.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: RefinedTheme.body.copyWith(color: RefinedTheme.textMuted),
            ),
          ),
          RefinedButton(
            text: 'Share',
            style: RefinedButtonStyle.primary,
            size: RefinedButtonSize.small,
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Progress shared successfully!'),
                  backgroundColor: RefinedTheme.accentBlue,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
