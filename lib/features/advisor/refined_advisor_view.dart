import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:skillforge/features/advisor/advisor_viewmodel.dart';
import 'package:skillforge/theme/refined_theme.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class RefinedAdvisorView extends StatefulWidget {
  const RefinedAdvisorView({super.key});

  @override
  State<RefinedAdvisorView> createState() => _RefinedAdvisorViewState();
}

class _RefinedAdvisorViewState extends State<RefinedAdvisorView>
    with TickerProviderStateMixin {
  late final TextEditingController _messageController;
  late final ScrollController _scrollController;
  late final AdvisorViewModel _viewModel;
  late final AnimationController _typingController;
  late final AnimationController _sendController;
  
  bool _isTyping = false;
  bool _hasMessages = false;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController();
    _scrollController = ScrollController();
    _typingController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _sendController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _viewModel = AdvisorViewModel();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _typingController.dispose();
    _sendController.dispose();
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
                child: _buildChatArea(),
              ),
              _buildInputArea(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: RefinedTheme.surfaceDark,
        border: Border(
          bottom: BorderSide(
            color: RefinedTheme.borderColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: RefinedTheme.primaryGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: RefinedTheme.accentShadow,
            ),
            child: PhosphorIcon(
              PhosphorIcons.robot(),
              color: RefinedTheme.textPrimary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Career Advisor',
                  style: RefinedTheme.title3,
                ),
                const SizedBox(height: 2),
                Text(
                  _hasMessages ? 'Always here to help' : 'Ready to guide your career journey',
                  style: RefinedTheme.caption.copyWith(
                    color: RefinedTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (_hasMessages)
            IconButton(
              onPressed: _clearChat,
              icon: PhosphorIcon(PhosphorIcons.trash()),
              style: IconButton.styleFrom(
                backgroundColor: RefinedTheme.surfaceVariant,
                foregroundColor: RefinedTheme.textMuted,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChatArea() {
    return Consumer<AdvisorViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.messages.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(20),
          itemCount: viewModel.messages.length + (_isTyping ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == viewModel.messages.length && _isTyping) {
              return _buildTypingIndicator();
            }
            
            final message = viewModel.messages[index];
            return _buildMessageBubble(message, index);
          },
        );
      },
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
                gradient: RefinedTheme.primaryGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: RefinedTheme.accentShadow,
              ),
              child: PhosphorIcon(
                PhosphorIcons.robot(),
                color: RefinedTheme.textPrimary,
                size: 48,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Welcome to your AI Career Advisor',
              style: RefinedTheme.title2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'I\'m here to help you with career guidance, resume tips, interview prep, and personalized advice.',
              style: RefinedTheme.body.copyWith(
                color: RefinedTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            _buildQuickActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    final quickActions = [
      {
        'title': 'Resume Review',
        'subtitle': 'Get feedback on your resume',
        'icon': PhosphorIcons.fileText(),
        'color': RefinedTheme.accentBlue,
      },
      {
        'title': 'Interview Prep',
        'subtitle': 'Practice interview questions',
        'icon': PhosphorIcons.chatCircle(),
        'color': RefinedTheme.accentGreen,
      },
      {
        'title': 'Career Advice',
        'subtitle': 'Get personalized guidance',
        'icon': PhosphorIcons.lightbulb(),
        'color': RefinedTheme.accentOrange,
      },
      {
        'title': 'Skill Assessment',
        'subtitle': 'Evaluate your skills',
        'icon': PhosphorIcons.star(),
        'color': RefinedTheme.accentPurple,
      },
    ];

    return Column(
      children: [
        Text(
          'Quick Actions',
          style: RefinedTheme.headline,
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: quickActions.length,
          itemBuilder: (context, index) {
            final action = quickActions[index];
            return _buildQuickActionCard(action);
          },
        ),
      ],
    );
  }

  Widget _buildQuickActionCard(Map<String, dynamic> action) {
    return InkWell(
      onTap: () => _sendQuickMessage(action['title']),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: RefinedTheme.surfaceDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: RefinedTheme.borderColor,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: action['color'].withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: PhosphorIcon(
                action['icon'],
                color: action['color'],
                size: 20,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              action['title'],
              style: RefinedTheme.caption.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              action['subtitle'],
              style: RefinedTheme.caption.copyWith(
                color: RefinedTheme.textMuted,
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, int index) {
    final isUser = message.isUser;
    final isLast = index == _viewModel.messages.length - 1;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: RefinedTheme.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: PhosphorIcon(
                PhosphorIcons.robot(),
                color: RefinedTheme.textPrimary,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isUser 
                    ? RefinedTheme.accentBlue 
                    : RefinedTheme.surfaceVariant,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isUser)
                    Text(
                      message.content,
                      style: RefinedTheme.body.copyWith(
                        color: RefinedTheme.textPrimary,
                      ),
                    )
                  else
                    MarkdownBody(
                      data: message.content,
                      styleSheet: MarkdownStyleSheet(
                        p: RefinedTheme.body.copyWith(
                          color: RefinedTheme.textPrimary,
                        ),
                        h1: RefinedTheme.title3.copyWith(
                          color: RefinedTheme.textPrimary,
                        ),
                        h2: RefinedTheme.headline.copyWith(
                          color: RefinedTheme.textPrimary,
                        ),
                        h3: RefinedTheme.headline.copyWith(
                          color: RefinedTheme.textPrimary,
                        ),
                        code: RefinedTheme.caption.copyWith(
                          color: RefinedTheme.accentBlue,
                          backgroundColor: RefinedTheme.surfaceDark,
                        ),
                        codeblockDecoration: BoxDecoration(
                          color: RefinedTheme.surfaceDark,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  if (isLast) ...[
                    const SizedBox(height: 8),
                    Text(
                      _formatTime(message.timestamp),
                      style: RefinedTheme.caption.copyWith(
                        color: isUser 
                            ? RefinedTheme.textPrimary.withOpacity(0.7)
                            : RefinedTheme.textMuted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: RefinedTheme.accentBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: PhosphorIcon(
                PhosphorIcons.user(),
                color: RefinedTheme.accentBlue,
                size: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: RefinedTheme.primaryGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: PhosphorIcon(
              PhosphorIcons.robot(),
              color: RefinedTheme.textPrimary,
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: RefinedTheme.surfaceVariant,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTypingDot(0),
                const SizedBox(width: 4),
                _buildTypingDot(1),
                const SizedBox(width: 4),
                _buildTypingDot(2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingDot(int index) {
    return AnimatedBuilder(
      animation: _typingController,
      builder: (context, child) {
        final delay = index * 0.2;
        final animationValue = (_typingController.value - delay).clamp(0.0, 1.0);
        final opacity = (animationValue * 2 - 1).abs();
        
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: RefinedTheme.textMuted.withOpacity(opacity),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: RefinedTheme.surfaceDark,
        border: Border(
          top: BorderSide(
            color: RefinedTheme.borderColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: RefinedTheme.surfaceVariant,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: RefinedTheme.borderColor,
                  width: 1,
                ),
              ),
              child: TextField(
                controller: _messageController,
                style: RefinedTheme.body,
                decoration: InputDecoration(
                  hintText: 'Ask me anything about your career...',
                  hintStyle: RefinedTheme.body.copyWith(
                    color: RefinedTheme.textMuted,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          AnimatedBuilder(
            animation: _sendController,
            builder: (context, child) {
              return Transform.scale(
                scale: 1.0 - (_sendController.value * 0.1),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: RefinedTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: RefinedTheme.accentShadow,
                  ),
                  child: IconButton(
                    onPressed: _messageController.text.trim().isNotEmpty ? _sendMessage : null,
                    icon: PhosphorIcon(
                      PhosphorIcons.paperPlaneTilt(),
                      color: RefinedTheme.textPrimary,
                      size: 20,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _sendQuickMessage(String action) {
    _messageController.text = action;
    _sendMessage();
  }

  void _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    setState(() {
      _hasMessages = true;
    });

    _messageController.clear();
    _sendController.forward().then((_) => _sendController.reverse());

    // Add user message
    _viewModel.addMessage(message, true);
    _scrollToBottom();

    // Show typing indicator
    setState(() {
      _isTyping = true;
    });
    _typingController.repeat();

    // Simulate AI response
    await Future.delayed(const Duration(seconds: 2));
    
    setState(() {
      _isTyping = false;
    });
    _typingController.stop();

    // Add AI response
    final response = _generateResponse(message);
    _viewModel.addMessage(response, false);
    _scrollToBottom();
  }

  String _generateResponse(String message) {
    // This would typically call the actual AI service
    final responses = {
      'Resume Review': '''# Resume Review Tips

Here are some key areas to focus on when reviewing your resume:

## 1. **Format & Structure**
- Use a clean, professional layout
- Keep it to 1-2 pages maximum
- Use consistent formatting throughout

## 2. **Content Quality**
- Use action verbs (achieved, developed, implemented)
- Quantify your achievements with numbers
- Tailor content to the specific job

## 3. **Key Sections**
- **Contact Info**: Professional email, LinkedIn
- **Summary**: 2-3 lines highlighting your value
- **Experience**: Most recent first, focus on results
- **Education**: Relevant degrees and certifications
- **Skills**: Technical and soft skills

Would you like me to review a specific section of your resume?''',
      
      'Interview Prep': '''# Interview Preparation Guide

Let me help you prepare for your upcoming interview:

## **Common Questions to Practice**

### Behavioral Questions
- "Tell me about a time you faced a challenge"
- "Describe a situation where you had to work in a team"
- "Give an example of a goal you achieved"

### Technical Questions
- Prepare examples of your work
- Practice explaining complex concepts simply
- Review job-specific technical skills

## **Interview Tips**
- Research the company thoroughly
- Prepare thoughtful questions to ask
- Practice your elevator pitch
- Dress appropriately for the role

What type of interview are you preparing for?''',
      
      'Career Advice': '''# Personalized Career Guidance

I'd be happy to provide career advice tailored to your situation:

## **Career Planning**
- **Assessment**: Evaluate your current skills and interests
- **Goal Setting**: Define short and long-term career objectives
- **Skill Development**: Identify areas for growth and improvement
- **Networking**: Build professional relationships in your field

## **Career Transitions**
- **Industry Changes**: How to pivot to a new field
- **Role Progression**: Steps to advance in your current path
- **Geographic Moves**: Considerations for relocating

## **Professional Development**
- **Learning Opportunities**: Courses, certifications, workshops
- **Mentorship**: Finding and working with mentors
- **Leadership**: Developing management and leadership skills

What specific aspect of your career would you like to discuss?''',
      
      'Skill Assessment': '''# Skill Assessment & Development

Let's evaluate your current skills and create a development plan:

## **Assessment Categories**

### **Technical Skills**
- Programming languages
- Software tools and platforms
- Industry-specific knowledge
- Certifications and credentials

### **Soft Skills**
- Communication and presentation
- Leadership and teamwork
- Problem-solving and critical thinking
- Adaptability and learning agility

### **Professional Skills**
- Project management
- Business acumen
- Industry knowledge
- Networking and relationship building

## **Next Steps**
1. Identify your strongest skills
2. Find areas for improvement
3. Create a learning plan
4. Set measurable goals

Which skills would you like to assess first?'''
    };

    return responses[message] ?? '''I understand you're asking about "$message". 

I'm here to help with various career-related topics including:

- **Resume writing and optimization**
- **Interview preparation and practice**
- **Career planning and goal setting**
- **Skill development and assessment**
- **Job search strategies**
- **Professional networking**
- **Industry insights and trends**

Could you provide more specific details about what you'd like help with? I'm here to give you personalized, actionable advice!''';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _clearChat() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: RefinedTheme.surfaceDark,
        title: Text(
          'Clear Chat',
          style: RefinedTheme.title3,
        ),
        content: Text(
          'Are you sure you want to clear all messages? This action cannot be undone.',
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
              _viewModel.clearChat();
              setState(() {
                _hasMessages = false;
              });
              Navigator.pop(context);
            },
            child: Text(
              'Clear',
              style: RefinedTheme.body.copyWith(color: RefinedTheme.accentRed),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
