import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../theme/refined_theme.dart';
import '../../widgets/refined/refined_card.dart';
import '../../widgets/refined/refined_button.dart';
import '../../providers/user_provider.dart';
import '../stats/refined_stats_screen.dart';
import '../assessment/refined_assessment_screen.dart';

class RefinedHomeView extends StatelessWidget {
  const RefinedHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RefinedTheme.primaryDark,
      body: SafeArea(
        child: Consumer<UserProvider>(
          builder: (context, userProvider, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, userProvider),
                  const SizedBox(height: 24),
                  _buildStatsSection(context, userProvider),
                  const SizedBox(height: 24),
                  _buildQuickActions(context),
                  const SizedBox(height: 24),
                  _buildRecentActivity(context, userProvider),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserProvider userProvider) {
    final name = userProvider.userData.name.isNotEmpty ? userProvider.userData.name : 'there';
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good Morning';
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
    } else {
      greeting = 'Good Evening';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: RefinedTheme.subhead,
        ),
        const SizedBox(height: 4),
        Text(
          name,
          style: RefinedTheme.largeTitle,
        ),
        const SizedBox(height: 8),
        Text(
          'Ready to advance your career?',
          style: RefinedTheme.body,
        ),
      ],
    );
  }

  Widget _buildStatsSection(BuildContext context, UserProvider userProvider) {
    return RefinedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Progress',
                style: RefinedTheme.title3,
              ),
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RefinedStatsScreen()),
                  );
                },
                icon: PhosphorIcon(PhosphorIcons.chartLine()),
                style: IconButton.styleFrom(
                  backgroundColor: RefinedTheme.accentBlue.withOpacity(0.1),
                  foregroundColor: RefinedTheme.accentBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Level',
                  '${userProvider.level}',
                  PhosphorIcons.crown(),
                  RefinedTheme.accentBlue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatItem(
                  'XP',
                  '${userProvider.xp}',
                  PhosphorIcons.star(),
                  RefinedTheme.accentOrange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatItem(
                  'Assessments',
                  '${userProvider.assessmentsTaken}',
                  PhosphorIcons.checkCircle(),
                  RefinedTheme.accentGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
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
        const SizedBox(height: 8),
        Text(
          value,
          style: RefinedTheme.title2.copyWith(color: color),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: RefinedTheme.caption1,
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: RefinedTheme.title3,
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            _buildActionCard(
              context,
              'BrainByte',
              'Test your knowledge',
              PhosphorIcons.star(),
              RefinedTheme.accentBlue,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RefinedAssessmentScreen()),
              ),
              isPrimary: true,
            ),
            _buildActionCard(
              context,
              'Career Paths',
              'Explore opportunities',
              PhosphorIcons.ladder(),
              RefinedTheme.accentPurple,
              () {},
            ),
            _buildActionCard(
              context,
              'Learning Plan',
              'Personalized roadmap',
              PhosphorIcons.book(),
              RefinedTheme.accentGreen,
              () {},
            ),
            _buildActionCard(
              context,
              'Mock Interview',
              'Practice sessions',
              PhosphorIcons.chatCircle(),
              RefinedTheme.accentOrange,
              () {},
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap, {
    bool isPrimary = false,
  }) {
    return RefinedCard(
      onTap: onTap,
      backgroundColor: isPrimary ? color.withOpacity(0.1) : null,
      border: isPrimary ? Border.all(color: color, width: 2) : null,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isPrimary ? color.withOpacity(0.2) : color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              boxShadow: isPrimary ? [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ] : null,
            ),
            child: PhosphorIcon(
              icon,
              color: color,
              size: isPrimary ? 26 : 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: isPrimary ? RefinedTheme.title3.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ) : RefinedTheme.headline,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: RefinedTheme.caption2.copyWith(
              color: isPrimary ? color.withOpacity(0.8) : RefinedTheme.textMuted,
              fontWeight: isPrimary ? FontWeight.w500 : FontWeight.w400,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          // Removed extra badge to avoid overflow in tight widths
        ],
      ),
    );
  }

  Widget _buildRecentActivity(BuildContext context, UserProvider userProvider) {
    final lastScore = userProvider.lastScore;
    final bestScore = userProvider.bestScore;
    final assessments = userProvider.assessmentsTaken;
    return RefinedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PhosphorIcon(
                PhosphorIcons.clock(),
                color: RefinedTheme.textSecondary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Recent Activity',
                style: RefinedTheme.title3,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (assessments > 0)
            Column(
              children: [
                _activityRow(
                  context,
                  icon: PhosphorIcons.target(),
                  label: 'Last Assessment',
                  value: '$lastScore% score',
                ),
                const SizedBox(height: 12),
                _activityRow(
                  context,
                  icon: PhosphorIcons.trophy(),
                  label: 'Best Score',
                  value: '$bestScore% best',
                ),
                const SizedBox(height: 12),
                _activityRow(
                  context,
                  icon: PhosphorIcons.bookOpen(),
                  label: 'Total Assessments',
                  value: '$assessments taken',
                ),
              ],
            )
          else
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: RefinedTheme.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  PhosphorIcon(
                    PhosphorIcons.clock(),
                    color: RefinedTheme.textMuted,
                    size: 32,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No recent activity',
                    style: RefinedTheme.headline,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Take an assessment to see your progress here',
                    style: RefinedTheme.caption1,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _activityRow(BuildContext context, {required IconData icon, required String label, required String value}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: RefinedTheme.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
          ),
          child: PhosphorIcon(icon, color: RefinedTheme.textSecondary, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: RefinedTheme.body.copyWith(color: RefinedTheme.textSecondary)),
        ),
        Text(value, style: RefinedTheme.headline),
      ],
    );
  }

  Widget _buildFloatingActionButton(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(seconds: 2),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.95 + (0.05 * value),
          child: Container(
            decoration: BoxDecoration(
              gradient: RefinedTheme.primaryGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: RefinedTheme.accentBlue.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: RefinedTheme.accentBlue.withOpacity(0.1),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const RefinedAssessmentScreen()),
                );
              },
              backgroundColor: Colors.transparent,
              foregroundColor: RefinedTheme.textPrimary,
              elevation: 0,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PhosphorIcon(
                    PhosphorIcons.sword(),
                    size: 24,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Start',
                    style: RefinedTheme.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      onEnd: () {
        // Animation will restart automatically
      },
    );
  }
}
