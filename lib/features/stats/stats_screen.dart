import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skillforge/providers/user_provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final int nextLevelXp = user.level * 100;
    final double progress = nextLevelXp == 0 ? 0 : (user.xp / nextLevelXp).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: const Text('Your Stats')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Level ${user.level}',
                    style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(value: progress, minHeight: 10),
                      ),
                      const SizedBox(height: 6),
                      Text('${user.xp} / $nextLevelXp XP'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _statTile(context, 'Assessments Taken', user.assessmentsTaken.toString()),
            _statTile(context, 'Best Score', '${user.bestScore}/100'),
            _statTile(context, 'Last Score', '${user.lastScore}/100'),
            const Spacer(),
            Text('Badges (coming soon): Streak Master, Perfect Score, Consistent Learner', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _statTile(BuildContext context, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}


