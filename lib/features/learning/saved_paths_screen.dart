import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:skillforge/theme/refined_theme.dart';
import 'package:skillforge/widgets/refined/refined_card.dart';
import 'package:skillforge/widgets/refined/refined_button.dart';
import 'package:skillforge/viewmodels/learning_plan_viewmodel.dart';
import 'package:skillforge/models/learning_path.dart';
import 'package:skillforge/features/learning/learning_plan_screen.dart';

class SavedPathsScreen extends StatefulWidget {
  const SavedPathsScreen({super.key});

  @override
  State<SavedPathsScreen> createState() => _SavedPathsScreenState();
}

class _SavedPathsScreenState extends State<SavedPathsScreen> {
  late LearningPlanViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = LearningPlanViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: RefinedTheme.primaryDark,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: PhosphorIcon(PhosphorIcons.caretLeft()),
            style: IconButton.styleFrom(foregroundColor: RefinedTheme.textPrimary),
          ),
          title: const Text('Saved Learning Paths', style: RefinedTheme.title2),
          centerTitle: false,
          actions: [
            IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LearningPlanScreen()),
              ),
              icon: PhosphorIcon(PhosphorIcons.plus()),
              style: IconButton.styleFrom(
                backgroundColor: RefinedTheme.accentBlue.withOpacity(0.1),
                foregroundColor: RefinedTheme.accentBlue,
              ),
            ),
          ],
        ),
        body: Consumer<LearningPlanViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.savedPaths.isEmpty) {
              return _buildEmptyState();
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatsHeader(viewModel),
                  const SizedBox(height: 24),
                  _buildPathsList(viewModel),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: RefinedTheme.accentBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: PhosphorIcon(
                PhosphorIcons.bookmark(),
                size: 48,
                color: RefinedTheme.accentBlue,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Saved Paths Yet',
              style: RefinedTheme.title2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first learning path to get started on your career journey',
              style: RefinedTheme.body.copyWith(
                color: RefinedTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            RefinedButton(
              text: 'Create Learning Path',
              style: RefinedButtonStyle.primary,
              size: RefinedButtonSize.large,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LearningPlanScreen()),
              ),
              icon: PhosphorIcon(PhosphorIcons.plus()),
              fullWidth: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsHeader(LearningPlanViewModel viewModel) {
    final totalPaths = viewModel.savedPaths.length;
    final completedPaths = viewModel.savedPaths.where((path) => path.isCompleted).length;
    final totalSteps = viewModel.savedPaths.fold<int>(0, (sum, path) => sum + path.totalSteps);
    final completedSteps = viewModel.savedPaths.fold<int>(0, (sum, path) => sum + path.completedSteps);

    return RefinedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PhosphorIcon(
                PhosphorIcons.chartLine(),
                color: RefinedTheme.accentBlue,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Your Learning Progress',
                style: RefinedTheme.title3,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Paths',
                  '$completedPaths/$totalPaths',
                  PhosphorIcons.ladder(),
                  RefinedTheme.accentBlue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatItem(
                  'Steps',
                  '$completedSteps/$totalSteps',
                  PhosphorIcons.listChecks(),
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            PhosphorIcon(icon, color: color, size: 16),
            const SizedBox(width: 8),
            Text(
              value,
              style: RefinedTheme.title2.copyWith(color: color),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: RefinedTheme.caption,
        ),
      ],
    );
  }

  Widget _buildPathsList(LearningPlanViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Saved Learning Paths',
          style: RefinedTheme.title3,
        ),
        const SizedBox(height: 16),
        ...viewModel.savedPaths.map((path) => _buildPathCard(path)).toList(),
      ],
    );
  }

  Widget _buildPathCard(LearningPath path) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: RefinedCard(
        onTap: () => _viewModel.loadPath(path.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: RefinedTheme.accentBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: PhosphorIcon(
                    PhosphorIcons.ladder(),
                    color: RefinedTheme.accentBlue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        path.title,
                        style: RefinedTheme.headline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        path.category,
                        style: RefinedTheme.caption.copyWith(
                          color: RefinedTheme.accentBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'delete') {
                      _showDeleteDialog(path);
                    } else if (value == 'view') {
                      _viewModel.loadPath(path.id);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'view',
                      child: Row(
                        children: [
                          PhosphorIcon(PhosphorIcons.eye()),
                          const SizedBox(width: 8),
                          const Text('View Details'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          PhosphorIcon(PhosphorIcons.trash()),
                          const SizedBox(width: 8),
                          const Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                  child: PhosphorIcon(
                    PhosphorIcons.dotsThree(),
                    color: RefinedTheme.textMuted,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              path.description,
              style: RefinedTheme.body.copyWith(
                color: RefinedTheme.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildProgressIndicator(path),
                ),
                const SizedBox(width: 12),
                Text(
                  '${(path.progress * 100).toInt()}%',
                  style: RefinedTheme.caption.copyWith(
                    color: RefinedTheme.accentBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                PhosphorIcon(
                  PhosphorIcons.listChecks(),
                  color: RefinedTheme.textMuted,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  '${path.completedSteps}/${path.totalSteps} steps',
                  style: RefinedTheme.caption,
                ),
                const SizedBox(width: 16),
                PhosphorIcon(
                  PhosphorIcons.clock(),
                  color: RefinedTheme.textMuted,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  '${path.totalEstimatedHours}h',
                  style: RefinedTheme.caption,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(LearningPath path) {
    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: RefinedTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: path.progress,
        child: Container(
          decoration: BoxDecoration(
            color: RefinedTheme.accentBlue,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(LearningPath path) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: RefinedTheme.surfaceDark,
        title: Text(
          'Delete Learning Path',
          style: RefinedTheme.title3,
        ),
        content: Text(
          'Are you sure you want to delete "${path.title}"? This action cannot be undone.',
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
          TextButton(
            onPressed: () {
              _viewModel.deletePath(path.id);
              Navigator.pop(context);
            },
            child: Text(
              'Delete',
              style: RefinedTheme.body.copyWith(color: RefinedTheme.accentRed),
            ),
          ),
        ],
      ),
    );
  }
}
