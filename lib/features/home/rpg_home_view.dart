import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/common/rpg_card.dart';
import '../../widgets/common/rpg_badge.dart';
import '../../widgets/common/rpg_icon.dart';
import '../../providers/user_provider.dart';
import '../stats/stats_screen.dart';
import '../assessment/assessment_screen.dart';

class RPGHomeView extends StatelessWidget {
  const RPGHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Consumer<UserProvider>(
          builder: (context, userProvider, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, userProvider),
                  const SizedBox(height: 24),
                  _buildPowerStats(context, userProvider),
                  const SizedBox(height: 24),
                  _buildQuickActions(context),
                  const SizedBox(height: 24),
                  _buildCurrentObjectives(context),
                  const SizedBox(height: 24),
                  _buildRecentBattles(context),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserProvider userProvider) {
    final name = userProvider.userData.name.isNotEmpty ? userProvider.userData.name : 'Warrior';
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'The Dungeon',
                  style: AppTextStyles.rpgTitle,
                ),
              ],
            ),
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const StatsScreen()),
                );
              },
              icon: RPGIconVariants.trophy(size: 28, glowing: true),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.blue.withOpacity(0.2),
              child: Text(
                name[0].toUpperCase(),
                style: AppTextStyles.heading3.copyWith(color: AppColors.blue),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyles.heading2,
                  ),
                  Text(
                    '@${name.toLowerCase()}',
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
            ),
            RPGBadgeVariants.level(userProvider.level),
          ],
        ),
      ],
    );
  }

  Widget _buildPowerStats(BuildContext context, UserProvider userProvider) {
    return RPGCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  RPGIconVariants.lightning(size: 20, glowing: true),
                  const SizedBox(width: 8),
                  Text(
                    'Power Stats',
                    style: AppTextStyles.heading3,
                  ),
                ],
              ),
              RPGBadge(
                text: '${userProvider.assessmentsTaken} battles',
                style: RPGBadgeStyle.primary,
                size: RPGBadgeSize.small,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Rating',
                  userProvider.bestScore.toString(),
                  RPGIconVariants.trophy(size: 24),
                  AppColors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Max Rating',
                  userProvider.bestScore.toString(),
                  RPGIconVariants.star(size: 24),
                  AppColors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Widget icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          icon,
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.rpgValue.copyWith(color: color),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Training Grounds',
          style: AppTextStyles.heading3,
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1.1,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            _buildActionCard(
              context,
              'Skill Assessment',
              'Test your knowledge',
              PhosphorIcons.sword(),
              AppColors.blue,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AssessmentScreen()),
              ),
              glowing: true,
            ),
            _buildActionCard(
              context,
              'Career Paths',
              'Choose your destiny',
              PhosphorIcons.ladder(),
              AppColors.purple,
              () {},
            ),
            _buildActionCard(
              context,
              'Learning Plan',
              'Master new skills',
              PhosphorIcons.book(),
              AppColors.green,
              () {},
            ),
            _buildActionCard(
              context,
              'Mock Interview',
              'Prepare for battle',
              PhosphorIcons.chatCircle(),
              AppColors.orange,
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
    bool glowing = false,
  }) {
    return RPGCard(
      onTap: onTap,
      glowing: glowing,
      glowColor: color,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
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
            title,
            style: AppTextStyles.labelLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentObjectives(BuildContext context) {
    return RPGCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RPGIconVariants.lightning(size: 20, glowing: true),
              const SizedBox(width: 8),
              Text(
                'Current Objectives',
                style: AppTextStyles.heading3,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildObjective(
            'Daily Quest',
            'Solve 3 problems today',
            '0/3',
            '0%',
            RPGIconVariants.star(size: 16),
            AppColors.red,
          ),
          const SizedBox(height: 12),
          _buildObjective(
            'Weekly Challenge',
            'Solve 15 problems this week',
            '1/15',
            '7%',
            RPGIconVariants.lightning(size: 16),
            AppColors.orange,
          ),
          const SizedBox(height: 12),
          _buildObjective(
            'Maintain Streak',
            'Keep solving daily',
            '0 days',
            '0%',
            RPGIconVariants.fire(size: 16),
            AppColors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildObjective(
    String title,
    String description,
    String progress,
    String percentage,
    Widget icon,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: icon,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.labelLarge,
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              progress,
              style: AppTextStyles.rpgValue.copyWith(color: color),
            ),
            Text(
              percentage,
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentBattles(BuildContext context) {
    return RPGCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RPGIconVariants.sword(size: 20, glowing: true),
              const SizedBox(width: 8),
              Text(
                'Recent Battles',
                style: AppTextStyles.heading3,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                RPGIconVariants.sword(size: 32, glowing: true),
                const SizedBox(height: 12),
                Text(
                  'No recent battles',
                  style: AppTextStyles.labelLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Start your first quest to see your progress here',
                  style: AppTextStyles.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
