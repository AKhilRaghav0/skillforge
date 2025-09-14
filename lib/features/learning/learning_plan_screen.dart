import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:skillforge/theme/refined_theme.dart';
import 'package:skillforge/widgets/refined/refined_button.dart';
import 'package:skillforge/widgets/refined/refined_card.dart';
import 'package:skillforge/viewmodels/learning_plan_viewmodel.dart';
import 'package:skillforge/models/learning_path.dart';

class LearningPlanScreen extends StatefulWidget {
  const LearningPlanScreen({super.key});

  @override
  State<LearningPlanScreen> createState() => _LearningPlanScreenState();
}

class _LearningPlanScreenState extends State<LearningPlanScreen> {
  late LearningPlanViewModel _viewModel;
  final TextEditingController _customPathController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = LearningPlanViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _customPathController.dispose();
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
          title: const Text('Learning Plan', style: RefinedTheme.title2),
          centerTitle: false,
        ),
        body: Consumer<LearningPlanViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.isLoading) {
              return _buildLoadingScreen();
            }

            if (viewModel.currentPath != null) {
              return _buildPathDetailScreen(viewModel.currentPath!);
            }

            return _buildPathSelectionScreen();
          },
        ),
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: RefinedTheme.accentBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: PhosphorIcon(
              PhosphorIcons.sparkle(),
              size: 40,
              color: RefinedTheme.accentBlue,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Generating your learning path...',
            style: RefinedTheme.title2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'This may take a few moments',
            style: RefinedTheme.body.copyWith(color: RefinedTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPathSelectionScreen() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose your learning path',
            style: RefinedTheme.title1,
          ),
          const SizedBox(height: 8),
          Text(
            'Select a specialization to generate a personalized learning roadmap',
            style: RefinedTheme.body.copyWith(color: RefinedTheme.textSecondary),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView(
              children: [
                // Predefined paths
                ...LearningPlanViewModel.availablePaths.map((path) {
                  final isSelected = _viewModel.selectedPath == path;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildPathOption(path, isSelected),
                  );
                }).toList(),
                
                // Custom path input
                const SizedBox(height: 16),
                _buildCustomPathInput(),
              ],
            ),
          ),
          const SizedBox(height: 24),
          RefinedButton(
            text: 'Generate Learning Plan',
            style: RefinedButtonStyle.primary,
            size: RefinedButtonSize.large,
            onPressed: _viewModel.selectedPath != null && _viewModel.selectedPath!.isNotEmpty ? _generatePlan : null,
            icon: PhosphorIcon(PhosphorIcons.sparkle()),
            fullWidth: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPathOption(String path, bool isSelected) {
    return InkWell(
      onTap: () {
        _viewModel.setSelectedPath(path);
        setState(() {});
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? RefinedTheme.accentBlue.withOpacity(0.1) : RefinedTheme.surfaceDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? RefinedTheme.accentBlue : RefinedTheme.borderColor,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected ? RefinedTheme.accentBlue : RefinedTheme.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: PhosphorIcon(
                  isSelected ? PhosphorIcons.checkCircle() : PhosphorIcons.circle(),
                  color: isSelected ? RefinedTheme.textPrimary : RefinedTheme.textSecondary,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                path,
                style: RefinedTheme.headline.copyWith(
                  color: isSelected ? RefinedTheme.accentBlue : RefinedTheme.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            PhosphorIcon(
              PhosphorIcons.caretRight(),
              color: RefinedTheme.textSecondary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomPathInput() {
    final isCustomSelected = _viewModel.selectedPath != null && 
        !LearningPlanViewModel.availablePaths.contains(_viewModel.selectedPath);
    
    return RefinedCard(
      backgroundColor: isCustomSelected ? RefinedTheme.accentBlue.withOpacity(0.1) : null,
      border: isCustomSelected ? Border.all(color: RefinedTheme.accentBlue) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PhosphorIcon(
                PhosphorIcons.pencil(),
                color: RefinedTheme.accentBlue,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Custom Path',
                style: RefinedTheme.headline.copyWith(
                  color: RefinedTheme.accentBlue,
                ),
              ),
              if (isCustomSelected) ...[
                const SizedBox(width: 8),
                PhosphorIcon(
                  PhosphorIcons.checkCircle(),
                  color: RefinedTheme.accentBlue,
                  size: 16,
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Enter your own specialization (e.g., "Rust Development with Web Experience")',
            style: RefinedTheme.caption.copyWith(
              color: RefinedTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _customPathController,
            style: RefinedTheme.body,
            decoration: InputDecoration(
              hintText: 'e.g., Rust Development, Blockchain, AI Ethics...',
              hintStyle: RefinedTheme.body.copyWith(
                color: RefinedTheme.textMuted,
              ),
              prefixIcon: PhosphorIcon(
                PhosphorIcons.ladder(),
                color: RefinedTheme.textMuted,
                size: 20,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: RefinedTheme.borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: RefinedTheme.borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: RefinedTheme.accentBlue),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: (value) {
              if (value.trim().isNotEmpty) {
                _viewModel.setSelectedPath(value.trim());
                setState(() {});
              } else {
                _viewModel.clearCurrentPath();
                setState(() {});
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPathDetailScreen(LearningPath path) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPathHeader(path),
          const SizedBox(height: 24),
          _buildPathStats(path),
          const SizedBox(height: 24),
          _buildStepsList(path),
          const SizedBox(height: 24),
          _buildActionButtons(path),
        ],
      ),
    );
  }

  Widget _buildPathHeader(LearningPath path) {
    return RefinedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: RefinedTheme.accentBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: PhosphorIcon(
                  PhosphorIcons.ladder(),
                  color: RefinedTheme.accentBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      path.title,
                      style: RefinedTheme.title2,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      path.category,
                      style: RefinedTheme.subhead.copyWith(
                        color: RefinedTheme.accentBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            path.description,
            style: RefinedTheme.body,
          ),
        ],
      ),
    );
  }

  Widget _buildPathStats(LearningPath path) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Steps',
            '${path.completedSteps}/${path.totalSteps}',
            PhosphorIcons.listChecks(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Hours',
            '${path.totalEstimatedHours}h',
            PhosphorIcons.clock(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Progress',
            '${(path.progress * 100).toInt()}%',
            PhosphorIcons.chartLine(),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return RefinedCard(
      child: Column(
        children: [
          PhosphorIcon(
            icon,
            color: RefinedTheme.accentBlue,
            size: 20,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: RefinedTheme.title3,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: RefinedTheme.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildStepsList(LearningPath path) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Learning Steps',
          style: RefinedTheme.title3,
        ),
        const SizedBox(height: 16),
        ...path.steps.asMap().entries.map((entry) {
          final index = entry.key;
          final step = entry.value;
          return _buildStepCard(step, index + 1);
        }).toList(),
      ],
    );
  }

  Widget _buildStepCard(LearningStep step, int stepNumber) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RefinedCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: step.isCompleted 
                        ? RefinedTheme.accentGreen 
                        : RefinedTheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: step.isCompleted
                        ? PhosphorIcon(
                            PhosphorIcons.check(),
                            color: RefinedTheme.textPrimary,
                            size: 16,
                          )
                        : Text(
                            '$stepNumber',
                            style: RefinedTheme.caption.copyWith(
                              color: RefinedTheme.textSecondary,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.title,
                        style: RefinedTheme.headline.copyWith(
                          color: step.isCompleted 
                              ? RefinedTheme.textSecondary 
                              : RefinedTheme.textPrimary,
                          decoration: step.isCompleted 
                              ? TextDecoration.lineThrough 
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${step.estimatedHours}h • ${step.difficulty.name}',
                        style: RefinedTheme.caption,
                      ),
                    ],
                  ),
                ),
                if (!step.isCompleted)
                  IconButton(
                    onPressed: () => _viewModel.markStepCompleted(step.id),
                    icon: PhosphorIcon(PhosphorIcons.circle()),
                    color: RefinedTheme.textMuted,
                  )
                else
                  IconButton(
                    onPressed: () => _viewModel.markStepIncomplete(step.id),
                    icon: PhosphorIcon(PhosphorIcons.checkCircle()),
                    color: RefinedTheme.accentGreen,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              step.description,
              style: RefinedTheme.body.copyWith(
                color: step.isCompleted 
                    ? RefinedTheme.textSecondary 
                    : RefinedTheme.textPrimary,
              ),
            ),
            if (step.resources.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Resources:',
                style: RefinedTheme.caption.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              ...step.resources.map((resource) => Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  '• $resource',
                  style: RefinedTheme.caption,
                ),
              )).toList(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(LearningPath path) {
    return Row(
      children: [
        Expanded(
          child: RefinedButton(
            text: 'Save Path',
            style: RefinedButtonStyle.secondary,
            size: RefinedButtonSize.medium,
            onPressed: _viewModel.saveCurrentPath,
            icon: PhosphorIcon(PhosphorIcons.bookmark()),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: RefinedButton(
            text: 'New Path',
            style: RefinedButtonStyle.primary,
            size: RefinedButtonSize.medium,
            onPressed: () {
              _viewModel.clearCurrentPath();
              setState(() {});
            },
            icon: PhosphorIcon(PhosphorIcons.plus()),
          ),
        ),
      ],
    );
  }

  Future<void> _generatePlan() async {
    if (_viewModel.selectedPath == null) return;
    
    await _viewModel.generateLearningPath(
      path: _viewModel.selectedPath!,
      experienceLevel: 'Intermediate', // TODO: Get from user profile
      timeHorizon: '3 months', // TODO: Get from user profile
    );
  }
}