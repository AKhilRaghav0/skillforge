import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../theme/refined_theme.dart';
import '../../widgets/refined/refined_card.dart';
import '../../widgets/refined/refined_button.dart';
import '../../providers/user_provider.dart';
import '../../features/onboarding/onboarding_viewmodel.dart';

class RefinedOnboardingView extends StatefulWidget {
  const RefinedOnboardingView({super.key});

  @override
  State<RefinedOnboardingView> createState() => _RefinedOnboardingViewState();
}

class _RefinedOnboardingViewState extends State<RefinedOnboardingView> {
  late OnboardingViewModel _viewModel;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _viewModel = OnboardingViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Scaffold(
        backgroundColor: RefinedTheme.primaryDark,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) {
                    // Page change is handled by the PageView controller
                    // The OnboardingViewModel will be updated through navigation buttons
                  },
                  children: const [
                    _WelcomePage(),
                    _ProfilePage(),
                    _SkillsPage(),
                    _GoalsPage(),
                  ],
                ),
              ),
              _buildNavigation(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            'Welcome to Climbly',
            style: RefinedTheme.largeTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Your personalized career journey starts here',
            style: RefinedTheme.subhead,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNavigation() {
    return Consumer<OnboardingViewModel>(
      builder: (context, viewModel, child) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _buildPageIndicator(),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (viewModel.currentPage > 0)
                    RefinedButton(
                      text: 'Back',
                      style: RefinedButtonStyle.ghost,
                      size: RefinedButtonSize.medium,
                      onPressed: () {
                        if (_viewModel.currentPage > 0) {
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                          _viewModel.previousPage();
                        }
                      },
                      icon: PhosphorIcon(PhosphorIcons.caretLeft()),
                    )
                  else
                    const SizedBox(width: 80),
                  
                  if (viewModel.isLastPage)
                    RefinedButton(
                      text: 'Get Started',
                      style: RefinedButtonStyle.primary,
                      size: RefinedButtonSize.medium,
                      onPressed: viewModel.canProceed ? _completeOnboarding : null,
                      icon: PhosphorIcon(PhosphorIcons.check()),
                    )
                  else
                    RefinedButton(
                      text: 'Next',
                      style: RefinedButtonStyle.primary,
                      size: RefinedButtonSize.medium,
                      onPressed: viewModel.canProceed ? () {
                        if (_viewModel.currentPage < 3) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                          _viewModel.nextPage();
                        }
                      } : null,
                      icon: PhosphorIcon(PhosphorIcons.arrowRight()),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPageIndicator() {
    return Consumer<OnboardingViewModel>(
      builder: (context, viewModel, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(4, (index) {
            final isActive = index <= viewModel.currentPage;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: isActive ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: isActive ? RefinedTheme.accentBlue : RefinedTheme.textMuted,
              ),
            );
          }),
        );
      },
    );
  }

  void _completeOnboarding() async {
    final userData = _viewModel.buildUserData();
    await context.read<UserProvider>().completeOnboarding(userData);
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: RefinedTheme.accentBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: RefinedTheme.accentBlue.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: PhosphorIcon(
              PhosphorIcons.rocket(),
              size: 48,
              color: RefinedTheme.accentBlue,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Ready to climb higher?',
            style: RefinedTheme.title1,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'We\'ll help you discover your strengths, set career goals, and create a personalized learning path that fits your schedule.',
            style: RefinedTheme.body,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage();

  @override
  Widget build(BuildContext context) {
    return Consumer<OnboardingViewModel>(
      builder: (context, viewModel, child) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tell us about yourself',
                style: RefinedTheme.title2,
              ),
              const SizedBox(height: 8),
              Text(
                'We\'ll use this information to personalize your experience',
                style: RefinedTheme.subhead,
              ),
              const SizedBox(height: 32),
              RefinedCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Name',
                      style: RefinedTheme.headline,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      onChanged: (value) => viewModel.name = value,
                      style: RefinedTheme.body,
                      decoration: InputDecoration(
                        hintText: 'Enter your name',
                        prefixIcon: PhosphorIcon(PhosphorIcons.user()),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Current Role',
                      style: RefinedTheme.headline,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      onChanged: (value) => viewModel.currentRole = value,
                      style: RefinedTheme.body,
                      decoration: InputDecoration(
                        hintText: 'e.g., Software Engineer, Designer',
                        prefixIcon: PhosphorIcon(PhosphorIcons.briefcase()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SkillsPage extends StatelessWidget {
  const _SkillsPage();

  final List<Map<String, dynamic>> _availableSkills = const [
    {'name': 'Web Development', 'icon': Icons.web},
    {'name': 'Mobile Development', 'icon': Icons.phone_android},
    {'name': 'Data Science', 'icon': Icons.analytics},
    {'name': 'Machine Learning', 'icon': Icons.psychology},
    {'name': 'DevOps', 'icon': Icons.settings},
    {'name': 'UI/UX Design', 'icon': Icons.design_services},
    {'name': 'Backend Development', 'icon': Icons.storage},
    {'name': 'Frontend Development', 'icon': Icons.front_hand},
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<OnboardingViewModel>(
      builder: (context, viewModel, child) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'What are your interests?',
                style: RefinedTheme.title2,
              ),
              const SizedBox(height: 8),
              Text(
                'Select the areas you\'d like to explore or improve',
                style: RefinedTheme.subhead,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _availableSkills.length,
                  itemBuilder: (context, index) {
                    final skill = _availableSkills[index];
                    final isSelected = viewModel.skills.contains(skill['name']);
                    
                    return RefinedCard(
                      onTap: () {
                        if (isSelected) {
                          viewModel.removeSkill(skill['name']);
                        } else {
                          viewModel.addSkill(skill['name']);
                        }
                      },
                      backgroundColor: isSelected ? RefinedTheme.accentBlue.withOpacity(0.1) : null,
                      border: isSelected ? Border.all(color: RefinedTheme.accentBlue) : null,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            skill['icon'],
                            size: 32,
                            color: isSelected ? RefinedTheme.accentBlue : RefinedTheme.textSecondary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            skill['name'],
                            style: RefinedTheme.callout.copyWith(
                              color: isSelected ? RefinedTheme.accentBlue : RefinedTheme.textPrimary,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GoalsPage extends StatelessWidget {
  const _GoalsPage();

  final List<String> _experienceLevels = const [
    'Beginner',
    'Intermediate',
    'Advanced',
    'Expert',
  ];

  final List<String> _timeHorizons = const [
    '1 month',
    '3 months',
    '6 months',
    '1 year',
    '2+ years',
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<OnboardingViewModel>(
      builder: (context, viewModel, child) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'What\'s your goal?',
                style: RefinedTheme.title2,
              ),
              const SizedBox(height: 8),
              Text(
                'Help us understand what you want to achieve',
                style: RefinedTheme.subhead,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Column(
                  children: [
                    RefinedCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Experience Level',
                            style: RefinedTheme.headline,
                          ),
                          const SizedBox(height: 16),
                          ..._experienceLevels.map((level) {
                            final isSelected = viewModel.experienceLevel == level;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: InkWell(
                                onTap: () => viewModel.experienceLevel = level,
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isSelected ? RefinedTheme.accentBlue.withOpacity(0.1) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    border: isSelected ? Border.all(color: RefinedTheme.accentBlue) : null,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                                        color: isSelected ? RefinedTheme.accentBlue : RefinedTheme.textMuted,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        level,
                                        style: RefinedTheme.callout.copyWith(
                                          color: isSelected ? RefinedTheme.accentBlue : RefinedTheme.textPrimary,
                                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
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
                    RefinedCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Time Horizon',
                            style: RefinedTheme.headline,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value: viewModel.timeHorizon.isNotEmpty ? viewModel.timeHorizon : null,
                            decoration: const InputDecoration(
                              hintText: 'Select timeframe',
                            ),
                            items: _timeHorizons.map((horizon) {
                              return DropdownMenuItem(
                                value: horizon,
                                child: Text(horizon),
                              );
                            }).toList(),
                            onChanged: (value) => viewModel.timeHorizon = value!,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}