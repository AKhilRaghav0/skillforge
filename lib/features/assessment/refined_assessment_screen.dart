import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:confetti/confetti.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/mcq.dart';
import '../../services/gemini_assessment_service.dart';
import '../../services/keys.dart';
import '../../viewmodels/mcq_view_model.dart';
import '../../theme/refined_theme.dart';
import '../../widgets/refined/refined_card.dart';
import '../../widgets/refined/refined_button.dart';

class RefinedAssessmentScreen extends StatelessWidget {
  const RefinedAssessmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MCQViewModel>(
      create: (_) => MCQViewModel(
        service: GeminiAssessmentService(apiKey: kGeminiApiKey),
      ),
      child: const _RefinedAssessmentScaffold(),
    );
  }
}

class _RefinedAssessmentScaffold extends StatefulWidget {
  const _RefinedAssessmentScaffold();

  @override
  State<_RefinedAssessmentScaffold> createState() => _RefinedAssessmentScaffoldState();
}

class _RefinedAssessmentScaffoldState extends State<_RefinedAssessmentScaffold> {
  late ConfettiController _confettiController;
  
  // Assessment setup state
  String _selectedCategory = 'Web Backend';
  String _selectedSubtopic = 'REST';
  AssessmentDifficulty _selectedDifficulty = AssessmentDifficulty.medium;

  // Category to subtopics mapping
  final Map<String, List<String>> _categorySubtopics = {
    'Web Backend': ['REST', 'GraphQL', 'Microservices', 'API Design', 'Database Design'],
    'Frontend': ['React', 'Vue.js', 'Angular', 'JavaScript', 'TypeScript', 'CSS/SCSS'],
    'Mobile': ['Flutter', 'React Native', 'Native iOS', 'Native Android', 'Swift', 'Kotlin'],
    'Data Science': ['Python', 'Machine Learning', 'Deep Learning', 'Statistics', 'SQL'],
    'DevOps': ['Docker', 'Kubernetes', 'AWS', 'CI/CD', 'Monitoring'],
    'Cloud': ['AWS', 'Azure', 'GCP', 'Serverless', 'Containers'],
  };

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _updateSubtopic();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _updateSubtopic() {
    final subtopics = _categorySubtopics[_selectedCategory] ?? ['General'];
    if (!subtopics.contains(_selectedSubtopic)) {
      _selectedSubtopic = subtopics.first;
    }
  }

  void _onCategoryChanged(String? category) {
    if (category != null) {
      setState(() {
        _selectedCategory = category;
        _updateSubtopic();
      });
    }
  }

  void _onSubtopicChanged(String? subtopic) {
    if (subtopic != null) {
      setState(() {
        _selectedSubtopic = subtopic;
      });
    }
  }

  void _onDifficultyChanged(AssessmentDifficulty difficulty) {
    setState(() {
      _selectedDifficulty = difficulty;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: PhosphorIcon(PhosphorIcons.caretLeft()),
          style: IconButton.styleFrom(
            foregroundColor: RefinedTheme.textPrimary,
          ),
        ),
        title: const Text('Skill Assessment', style: RefinedTheme.title2),
        centerTitle: false,
      ),
      body: Consumer<MCQViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return _buildLoadingScreen();
          }

          if (viewModel.session == null) {
            return _buildSetupScreen(viewModel);
          }

          if (viewModel.session!.questions.isEmpty) {
            return _buildErrorScreen();
          }

          if (viewModel.session!.completedAtMs != null) {
            return _buildResultScreen(viewModel);
          }

          return _buildQuestionScreen(viewModel);
        },
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: RefinedTheme.accentBlue,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: RefinedTheme.accentBlue.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    duration: const Duration(seconds: 2),
                    tween: Tween(begin: 0.0, end: 1.0),
                    builder: (context, value, child) {
                      return Transform.rotate(
                        angle: value * 2 * 3.14159, // Full rotation
                        child: PhosphorIcon(
                          PhosphorIcons.sword(),
                          size: 48,
                          color: RefinedTheme.textPrimary,
                        ),
                      );
                    },
                    onEnd: () {
                      // Animation will restart automatically
                    },
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: RefinedTheme.textPrimary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          AnimatedTextKit(
            animatedTexts: [
              TypewriterAnimatedText(
                'Generating your personalized quiz...',
                textStyle: RefinedTheme.title3,
                speed: const Duration(milliseconds: 100),
              ),
              TypewriterAnimatedText(
                'Crafting intelligent questions...',
                textStyle: RefinedTheme.title3,
                speed: const Duration(milliseconds: 100),
              ),
              TypewriterAnimatedText(
                'Preparing your skill evaluation...',
                textStyle: RefinedTheme.title3,
                speed: const Duration(milliseconds: 100),
              ),
              TypewriterAnimatedText(
                'Almost ready to begin...',
                textStyle: RefinedTheme.title3,
                speed: const Duration(milliseconds: 100),
              ),
            ],
            isRepeatingAnimation: true,
          ),
          const SizedBox(height: 16),
          Text(
            'Creating the perfect quiz for your skill level',
            style: RefinedTheme.subhead,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: RefinedTheme.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: RefinedTheme.error, width: 2),
              ),
              child: PhosphorIcon(
                PhosphorIcons.warning(),
                size: 48,
                color: RefinedTheme.error,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Failed to Load Questions',
              style: RefinedTheme.title2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'We couldn\'t generate questions for your assessment. This might be due to a network issue or API problem.',
              style: RefinedTheme.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            RefinedButton(
              text: 'Try Again',
              style: RefinedButtonStyle.primary,
              size: RefinedButtonSize.large,
              onPressed: () {
                // Reset the session and go back to setup
                context.read<MCQViewModel>().resetSession();
              },
              icon: PhosphorIcon(PhosphorIcons.arrowClockwise()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetupScreen(MCQViewModel viewModel) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose Your Assessment',
            style: RefinedTheme.title1,
          ),
          const SizedBox(height: 8),
          Text(
            'Select the skills you want to test and customize your experience',
            style: RefinedTheme.subhead,
          ),
          const SizedBox(height: 32),
          
          // Category Selection
          RefinedCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Category',
                  style: RefinedTheme.headline,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    hintText: 'Select a category',
                  ),
                  items: _categorySubtopics.keys.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: _onCategoryChanged,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Subtopic Selection
          RefinedCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Subtopic',
                  style: RefinedTheme.headline,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedSubtopic,
                  decoration: const InputDecoration(
                    hintText: 'Select a subtopic',
                  ),
                  items: (_categorySubtopics[_selectedCategory] ?? ['General']).map((subtopic) {
                    return DropdownMenuItem(
                      value: subtopic,
                      child: Text(subtopic),
                    );
                  }).toList(),
                  onChanged: _onSubtopicChanged,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Difficulty Selection
          RefinedCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Difficulty',
                  style: RefinedTheme.headline,
                ),
                const SizedBox(height: 16),
                Row(
                  children: AssessmentDifficulty.values.map((difficulty) {
                    final isSelected = difficulty == _selectedDifficulty;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: RefinedButton(
                          text: difficulty.name.toUpperCase(),
                          style: isSelected ? RefinedButtonStyle.primary : RefinedButtonStyle.ghost,
                          size: RefinedButtonSize.small,
                          onPressed: () => _onDifficultyChanged(difficulty),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Selection Preview
          RefinedCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Assessment Preview',
                  style: RefinedTheme.headline,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: RefinedTheme.accentBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: RefinedTheme.accentBlue.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          PhosphorIcon(PhosphorIcons.book(), color: RefinedTheme.accentBlue),
                          const SizedBox(width: 8),
                          Text(
                            'Category: $_selectedCategory',
                            style: RefinedTheme.body.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          PhosphorIcon(PhosphorIcons.tag(), color: RefinedTheme.accentBlue),
                          const SizedBox(width: 8),
                          Text(
                            'Subtopic: $_selectedSubtopic',
                            style: RefinedTheme.body.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          PhosphorIcon(PhosphorIcons.trophy(), color: RefinedTheme.accentBlue),
                          const SizedBox(width: 8),
                          Text(
                            'Difficulty: ${_selectedDifficulty.name.toUpperCase()}',
                            style: RefinedTheme.body.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Start Button - Enhanced Design
          Center(
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 300),
              child: RefinedButton(
                text: 'Start Assessment',
                style: RefinedButtonStyle.primary,
                size: RefinedButtonSize.large,
                fullWidth: true,
                onPressed: () => viewModel.startSession(
                  category: _selectedCategory,
                  subtopic: _selectedSubtopic,
                  difficulty: _selectedDifficulty,
                  numQuestions: 10,
                ),
                icon: PhosphorIcon(PhosphorIcons.play()),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Additional Info
          Center(
            child: Text(
              '10 questions • ${_selectedDifficulty.name} difficulty',
              style: RefinedTheme.caption.copyWith(
                color: RefinedTheme.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionScreen(MCQViewModel viewModel) {
    final session = viewModel.session!;
    final question = session.questions[viewModel.currentIndex];
    final currentAnswer = viewModel.answers[viewModel.currentIndex];
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress Header
          _buildProgressHeader(session, viewModel),
          
          const SizedBox(height: 24),
          
          // Question Card
          RefinedCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: RefinedTheme.accentBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: RefinedTheme.accentBlue),
                      ),
                      child: Text(
                        'Question ${viewModel.currentIndex + 1}',
                        style: RefinedTheme.caption.copyWith(
                          color: RefinedTheme.accentBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildStatsChips(viewModel),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  question.stem,
                  style: RefinedTheme.title3,
                ),
                const SizedBox(height: 24),
                ...question.displayOptions.asMap().entries.map((entry) {
                  final index = entry.key;
                  final option = entry.value;
                  final isSelected = currentAnswer.selectedIndex == index;
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () => viewModel.selectAnswer(index),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected 
                              ? RefinedTheme.accentBlue.withOpacity(0.1)
                              : (Theme.of(context).brightness == Brightness.dark
                                  ? RefinedTheme.surfaceDark
                                  : RefinedTheme.surfaceVariantLight),
                          borderRadius: BorderRadius.circular(12),
                          border: isSelected 
                              ? Border.all(color: RefinedTheme.accentBlue)
                              : Border.all(color: Theme.of(context).brightness == Brightness.dark
                                  ? RefinedTheme.borderColor
                                  : RefinedTheme.borderColorLight),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected ? RefinedTheme.accentBlue : RefinedTheme.textMuted,
                              ),
                              child: Center(
                                child: Text(
                                  String.fromCharCode(65 + index), // A, B, C, D
                                  style: RefinedTheme.caption.copyWith(
                                    color: isSelected ? RefinedTheme.textPrimary : RefinedTheme.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                option,
                                style: RefinedTheme.body.copyWith(
                                  color: isSelected ? RefinedTheme.accentBlue : RefinedTheme.textPrimary,
                                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Navigation Buttons
          Row(
            children: [
              if (viewModel.currentIndex > 0)
                Expanded(
                  child: RefinedButton(
                    text: 'Previous',
                    style: RefinedButtonStyle.ghost,
                    size: RefinedButtonSize.medium,
                    onPressed: () => viewModel.previousQuestion(),
                    icon: PhosphorIcon(PhosphorIcons.caretLeft()),
                  ),
                ),
              if (viewModel.currentIndex > 0) const SizedBox(width: 16),
              Expanded(
                child: RefinedButton(
                  text: viewModel.currentIndex == session.questions.length - 1 ? 'Finish' : 'Next',
                  style: RefinedButtonStyle.primary,
                  size: RefinedButtonSize.medium,
                  onPressed: currentAnswer.selectedIndex != -1
                      ? () => viewModel.currentIndex == session.questions.length - 1
                          ? viewModel.completeSession()
                          : viewModel.nextQuestion()
                      : null,
                  icon: PhosphorIcon(
                    viewModel.currentIndex == session.questions.length - 1
                        ? PhosphorIcons.check()
                        : PhosphorIcons.arrowRight(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultScreen(MCQViewModel viewModel) {
    final session = viewModel.session!;
    final score = session.scorePercent;
    final correctAnswers = viewModel.answers.where((answer) => answer.isCorrect).length;
    
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Assessment Complete!',
                style: RefinedTheme.title1,
              ),
              const SizedBox(height: 8),
              Text(
                'Great job on completing your skill assessment',
                style: RefinedTheme.subhead,
              ),
              const SizedBox(height: 32),
              
              // Result Card
              RefinedCard(
                child: Column(
                  children: [
                    // Score Display
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: RefinedTheme.accentBlue,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: RefinedTheme.accentBlue.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '$score%',
                          style: RefinedTheme.largeTitle.copyWith(
                            color: RefinedTheme.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _getScoreMessage(score),
                      style: RefinedTheme.title3,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'You answered $correctAnswers out of ${session.questions.length} questions correctly',
                      style: RefinedTheme.body,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    
                    // Action Buttons
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: RefinedButton(
                                text: 'Share Result',
                                style: RefinedButtonStyle.secondary,
                                size: RefinedButtonSize.medium,
                                onPressed: () => _shareResult(score),
                                icon: PhosphorIcon(PhosphorIcons.share()),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: RefinedButton(
                                text: 'Review',
                                style: RefinedButtonStyle.ghost,
                                size: RefinedButtonSize.medium,
                                onPressed: () => _showReviewDialog(session, viewModel),
                                icon: PhosphorIcon(PhosphorIcons.eye()),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: SizedBox(
                            width: 280,
                            child: RefinedButton(
                              text: 'Take Another Assessment',
                              style: RefinedButtonStyle.primary,
                              size: RefinedButtonSize.large,
                              fullWidth: true,
                              onPressed: () => context.read<MCQViewModel>().resetSession(),
                              icon: PhosphorIcon(PhosphorIcons.arrowClockwise()),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Stats
              RefinedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Assessment Details',
                      style: RefinedTheme.headline,
                    ),
                    const SizedBox(height: 16),
                    _buildStatRow('Category', session.category),
                    _buildStatRow('Subtopic', session.subtopic),
                    _buildStatRow('Difficulty', session.difficulty.name),
                    _buildStatRow('Questions', '${session.questions.length}'),
                    _buildStatRow('Correct Answers', '$correctAnswers'),
                    _buildStatRow('XP Earned', '+${viewModel.xp}'),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Take Another Assessment
              RefinedButton(
                text: 'Take Another Assessment',
                style: RefinedButtonStyle.primary,
                size: RefinedButtonSize.large,
                onPressed: () {
                  // Reset the view model by creating a new one
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (context) => const RefinedAssessmentScreen()),
                  );
                },
                icon: PhosphorIcon(PhosphorIcons.arrowClockwise()),
              ),
            ],
          ),
        ),
        
        // Confetti
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirection: 1.57, // Down
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              RefinedTheme.accentBlue,
              RefinedTheme.accentGreen,
              RefinedTheme.accentPurple,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressHeader(MCQSession session, MCQViewModel viewModel) {
    return RefinedCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress',
                style: RefinedTheme.headline,
              ),
              Text(
                '${viewModel.currentIndex + 1} / ${session.questions.length}',
                style: RefinedTheme.callout,
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (viewModel.currentIndex + 1) / session.questions.length,
            backgroundColor: Theme.of(context).brightness == Brightness.dark
                ? RefinedTheme.surfaceDark
                : RefinedTheme.surfaceVariantLight,
            valueColor: AlwaysStoppedAnimation<Color>(RefinedTheme.accentBlue),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsChips(MCQViewModel viewModel) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildChip(PhosphorIcons.star(), '${viewModel.xp} XP'),
        const SizedBox(width: 8),
        _buildChip(PhosphorIcons.flame(), '${viewModel.streak}'),
        if (viewModel.session?.difficulty == AssessmentDifficulty.hard) ...[
          const SizedBox(width: 8),
          _buildChip(PhosphorIcons.heart(), '${viewModel.lives}'),
        ],
      ],
    );
  }

  Widget _buildChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: RefinedTheme.accentBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: RefinedTheme.accentBlue.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(icon, size: 16, color: RefinedTheme.accentBlue),
          const SizedBox(width: 4),
          Text(
            text,
            style: RefinedTheme.caption.copyWith(
              color: RefinedTheme.accentBlue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: RefinedTheme.body),
          Text(value, style: RefinedTheme.body.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  String _getScoreMessage(int score) {
    if (score >= 90) return 'Outstanding! You\'re a true expert!';
    if (score >= 80) return 'Excellent work! You\'re very skilled!';
    if (score >= 70) return 'Good job! You\'re on the right track!';
    if (score >= 60) return 'Not bad! Keep practicing!';
    return 'Keep learning! Every expert was once a beginner!';
  }

  void _shareResult(int score) {
    // Simple share using share_plus (text-based). Image generation can be added later.
    Share.share('I scored $score% on my Climbly Skill Assessment! #Climbly');
  }

  void _showReviewDialog(MCQSession session, MCQViewModel viewModel) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? RefinedTheme.primaryDark
          : RefinedTheme.primaryLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: RefinedTheme.textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Review Questions',
                style: RefinedTheme.title2,
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: session.questions.length,
                itemBuilder: (context, index) {
                  final question = session.questions[index];
                  final selectedAnswer = viewModel.answers[index];
                  
                  return RefinedCard(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Question ${index + 1}',
                          style: RefinedTheme.caption.copyWith(
                            color: RefinedTheme.accentBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(question.stem, style: RefinedTheme.body),
                        const SizedBox(height: 12),
                        ...question.displayOptions.asMap().entries.map((entry) {
                          final answerIndex = entry.key;
                          final option = entry.value;
                          final isSelected = selectedAnswer.selectedIndex == answerIndex;
                          final isCorrect = answerIndex == question.displayCorrectIndex;
                          
                          Color backgroundColor;
                          Color textColor;
                          Color borderColor;
                          
                          if (isCorrect) {
                            backgroundColor = RefinedTheme.accentGreen.withOpacity(0.1);
                            textColor = RefinedTheme.accentGreen;
                            borderColor = RefinedTheme.accentGreen;
                          } else if (isSelected && !isCorrect) {
                            backgroundColor = RefinedTheme.accentRed.withOpacity(0.1);
                            textColor = RefinedTheme.accentRed;
                            borderColor = RefinedTheme.accentRed;
                          } else {
                            final bool isDark = Theme.of(context).brightness == Brightness.dark;
                            backgroundColor = isDark ? RefinedTheme.surfaceDark : RefinedTheme.surfaceVariantLight;
                            textColor = isDark ? RefinedTheme.textSecondary : RefinedTheme.textSecondaryLight;
                            borderColor = isDark ? RefinedTheme.borderColor : RefinedTheme.borderColorLight;
                          }
                          
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: backgroundColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: textColor,
                                  ),
                                  child: Center(
                                    child: Text(
                                      String.fromCharCode(65 + answerIndex),
                                      style: RefinedTheme.caption.copyWith(
                                        color: RefinedTheme.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    option,
                                    style: RefinedTheme.body.copyWith(color: textColor),
                                  ),
                                ),
                                if (isCorrect)
                                  PhosphorIcon(
                                    PhosphorIcons.check(),
                                    color: RefinedTheme.accentGreen,
                                    size: 20,
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}