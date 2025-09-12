import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/mcq.dart';
import '../../services/gemini_assessment_service.dart';
import '../../services/keys.dart';
import '../../viewmodels/mcq_view_model.dart';
import 'package:confetti/confetti.dart';
import 'package:skillforge/providers/user_provider.dart';
import 'result_card.dart';

class AssessmentScreen extends StatelessWidget {
  const AssessmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MCQViewModel>(
      create: (_) => MCQViewModel(
        service: GeminiAssessmentService(apiKey: kGeminiApiKey),
      ),
      child: const _AssessmentScaffold(),
    );
  }
}

class _RpgBadges extends StatelessWidget {
  const _RpgBadges({required this.xp, required this.streak, required this.lives, required this.hard});

  final int xp;
  final int streak;
  final int lives;
  final bool hard;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _chip(context, Icons.local_fire_department, '$streak'),
        const SizedBox(width: 8),
        _chip(context, Icons.star, '$xp XP'),
        if (hard) ...[
          const SizedBox(width: 8),
          _chip(context, Icons.favorite, 'x$lives'),
        ],
      ],
    );
  }

  Widget _chip(BuildContext context, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14),
          const SizedBox(width: 6),
          Text(text, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _AssessmentScaffold extends StatefulWidget {
  const _AssessmentScaffold();

  @override
  State<_AssessmentScaffold> createState() => _AssessmentScaffoldState();
}

class _AssessmentScaffoldState extends State<_AssessmentScaffold> {
  String category = 'Web Backend';
  String subtopic = 'REST';
  AssessmentDifficulty difficulty = AssessmentDifficulty.easy;
  final ConfettiController _confetti = ConfettiController(duration: const Duration(seconds: 2));

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MCQViewModel>();
    final session = vm.session;
    return Scaffold(
      appBar: AppBar(title: const Text('Skill Assessment')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: vm.isLoading
            ? _buildLoading()
            : session == null
                ? _buildConfigurator(context)
                : Stack(
                    children: [
                      _buildQuiz(context, vm),
                      Align(
                        alignment: Alignment.topCenter,
                        child: ConfettiWidget(confettiController: _confetti, blastDirectionality: BlastDirectionality.explosive, shouldLoop: false),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _buildLoading() {
    final texts = <String>[
      'Scouting dungeons for worthy challenges...',
      'Negotiating with quiz masters...',
      'Rolling dice for difficulty balance...',
      'Forging questions with Gemini 🔮',
    ];
    return Center(
      child: TweenAnimationBuilder<double>(
        duration: const Duration(seconds: 2),
        tween: Tween<double>(begin: 0, end: 1),
        curve: Curves.easeInOut,
        onEnd: () {},
        builder: (context, value, child) {
          final idx = DateTime.now().second % texts.length;
          final dots = '.' * ((DateTime.now().millisecond ~/ 333) + 1);
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text('⚡ Pikachu is fetching quests!'),
              const SizedBox(height: 16),
              const SizedBox(
                height: 48,
                width: 48,
                child: CircularProgressIndicator(strokeWidth: 4),
              ),
              const SizedBox(height: 16),
              Opacity(
                opacity: value,
                child: Text('${texts[idx]}$dots'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildConfigurator(BuildContext context) {
    final vm = context.read<MCQViewModel>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text('Category'),
        const SizedBox(height: 8),
        DropdownButton<String>(
          value: category,
          items: const <DropdownMenuItem<String>>[
            DropdownMenuItem(value: 'Web Backend', child: Text('Web Backend')),
            DropdownMenuItem(value: 'Web Frontend', child: Text('Web Frontend')),
            DropdownMenuItem(value: 'Databases', child: Text('Databases')),
          ],
          onChanged: (String? v) => setState(() => category = v ?? category),
        ),
        const SizedBox(height: 16),
        const Text('Subtopic'),
        const SizedBox(height: 8),
        DropdownButton<String>(
          value: subtopic,
          items: const <DropdownMenuItem<String>>[
            DropdownMenuItem(value: 'REST', child: Text('REST')),
            DropdownMenuItem(value: 'Auth', child: Text('Auth')),
            DropdownMenuItem(value: 'Caching', child: Text('Caching')),
          ],
          onChanged: (String? v) => setState(() => subtopic = v ?? subtopic),
        ),
        const SizedBox(height: 16),
        const Text('Difficulty'),
        const SizedBox(height: 8),
        SegmentedButton<AssessmentDifficulty>(
          segments: const <ButtonSegment<AssessmentDifficulty>>[
            ButtonSegment(value: AssessmentDifficulty.easy, label: Text('Easy')),
            ButtonSegment(value: AssessmentDifficulty.medium, label: Text('Medium')),
            ButtonSegment(value: AssessmentDifficulty.hard, label: Text('Hard')),
          ],
          selected: <AssessmentDifficulty>{difficulty},
          onSelectionChanged: (Set<AssessmentDifficulty> v) {
            setState(() => difficulty = v.first);
          },
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              vm.startSession(
                category: category,
                subtopic: subtopic,
                difficulty: difficulty,
                numQuestions: 10,
              );
            },
            child: const Text('Start Assessment'),
          ),
        )
      ],
    );
  }

  Widget _buildQuiz(BuildContext context, MCQViewModel vm) {
    final session = vm.session!;
    final q = session.questions[vm.currentIndex];
    final answer = vm.answers[vm.currentIndex];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: [
            Text('${vm.currentIndex + 1}/${session.questions.length}', style: Theme.of(context).textTheme.labelLarge),
            const Spacer(),
            _RpgBadges(xp: vm.xp, streak: vm.streak, lives: vm.lives, hard: session.difficulty == AssessmentDifficulty.hard),
          ],
        ),
        const SizedBox(height: 12),
        Text(q.stem, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        for (int i = 0; i < q.options.length; i++)
          Card(
            color: answer.answeredAtMs == 0
                ? null
                : (i == q.correctIndex
                    ? Colors.green.withOpacity(0.15)
                    : (i == answer.selectedIndex ? Colors.red.withOpacity(0.15) : null)),
            child: ListTile(
              title: Text(q.options[i]),
              onTap: answer.answeredAtMs == 0 ? () => vm.selectAnswer(i) : null,
            ),
          ),
        const Spacer(),
        Row(
          children: <Widget>[
            OutlinedButton(
              onPressed: vm.currentIndex > 0 ? vm.previousQuestion : null,
              child: const Text('Back'),
            ),
            const SizedBox(width: 12),
            if (vm.currentIndex < session.questions.length - 1)
              FilledButton(
                onPressed: vm.nextQuestion,
                child: const Text('Next'),
              )
            else
              FilledButton(
                onPressed: () {
                  vm.completeSession();
                  final score = vm.calculateScorePercent();
                  if (score >= 70) _confetti.play();
                  // Grant XP to user profile
                  final baseXp = vm.xp + score; // in-session xp + score bonus
                  // ignore: use_build_context_synchronously
                  context.read<UserProvider>().addXp(baseXp);
                  // Record assessment stats
                  // ignore: use_build_context_synchronously
                  context.read<UserProvider>().recordAssessment(score);
                  showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Assessment Complete'),
                      content: SingleChildScrollView(child: ResultCard(session: vm.session!)),
                      actions: <Widget>[
                        TextButton(
                          onPressed: () async {
                            await shareResultPdf(vm.session!);
                          },
                          child: const Text('Share'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            // Open review mode (simple: scroll through questions)
                            _openReview(context, vm);
                          },
                          child: const Text('Review'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('OK'),
                        )
                      ],
                    ),
                  );
                },
                child: const Text('Finish'),
              ),
          ],
        )
      ],
    );
  }

  void _openReview(BuildContext context, MCQViewModel vm) {
    final session = vm.session!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          builder: (context, scroll) {
            return ListView.builder(
              controller: scroll,
              padding: const EdgeInsets.all(16),
              itemCount: session.questions.length,
              itemBuilder: (context, i) {
                final q = session.questions[i];
                final a = vm.answers[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${i + 1}. ${q.stem}', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      for (int j = 0; j < q.options.length; j++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                j == q.correctIndex
                                    ? Icons.check_circle_outline
                                    : (j == a.selectedIndex ? Icons.cancel_outlined : Icons.circle_outlined),
                                size: 16,
                                color: j == q.correctIndex
                                    ? Colors.green
                                    : (j == a.selectedIndex ? Colors.red : Theme.of(context).colorScheme.onSurfaceVariant),
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(q.options[j])),
                            ],
                          ),
                        ),
                      if (q.explanation != null) ...[
                        const SizedBox(height: 8),
                        Text('Why: ${q.explanation!}', style: Theme.of(context).textTheme.bodySmall),
                      ]
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}


