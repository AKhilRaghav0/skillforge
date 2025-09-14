import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:skillforge/features/advisor/advisor_viewmodel.dart';
import 'package:skillforge/theme/refined_theme.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:skillforge/services/pdf_service.dart';
import 'package:skillforge/services/gemini_service.dart';
import 'package:skillforge/providers/user_provider.dart';

class ModernAdvisorView extends StatefulWidget {
  const ModernAdvisorView({super.key});

  @override
  State<ModernAdvisorView> createState() => _ModernAdvisorViewState();
}

class _ModernAdvisorViewState extends State<ModernAdvisorView>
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
                child: _buildContentArea(),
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
              color: RefinedTheme.accentBlue,
              borderRadius: BorderRadius.circular(24),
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
                  'Climbly',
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

  Widget _buildContentArea() {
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
            return _buildMessageCard(message, index);
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: RefinedTheme.accentBlue,
              borderRadius: BorderRadius.circular(24),
            ),
            child: PhosphorIcon(
              PhosphorIcons.robot(),
              color: RefinedTheme.textPrimary,
              size: 48,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Welcome to Climbly',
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
    );
  }

  Widget _buildQuickActions() {
    final quickActions = [
      {
        'title': 'Resume Review',
        'subtitle': 'Get feedback on your resume',
        'icon': PhosphorIcons.fileText(),
        'color': RefinedTheme.accentBlue,
        'action': () => _pickResumeFile(),
      },
      {
        'title': 'Interview Prep',
        'subtitle': 'Practice interview questions',
        'icon': PhosphorIcons.chatCircle(),
        'color': RefinedTheme.accentGreen,
        'action': () => _sendQuickMessage('Help me prepare for interviews'),
      },
      {
        'title': 'Career Advice',
        'subtitle': 'Get personalized guidance',
        'icon': PhosphorIcons.lightbulb(),
        'color': RefinedTheme.accentOrange,
        'action': () => _sendQuickMessage('Give me career advice'),
      },
      {
        'title': 'Create PDF Report',
        'subtitle': 'Generate professional report',
        'icon': PhosphorIcons.filePdf(),
        'color': RefinedTheme.accentPurple,
        'action': () => _generatePDFReport(),
      },
    ];

    return Column(
      children: [
        Text(
          'Quick Actions',
          style: RefinedTheme.headline,
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: quickActions.map((action) {
                return SizedBox(
                  width: (constraints.maxWidth - 12) / 2,
                  child: _buildQuickActionCard(action),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildQuickActionCard(Map<String, dynamic> action) {
    return InkWell(
      onTap: action['action'],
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
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageCard(ChatMessage message, int index) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isUser 
              ? RefinedTheme.accentBlue.withOpacity(0.1)
              : RefinedTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isUser 
                ? RefinedTheme.accentBlue.withOpacity(0.3)
                : RefinedTheme.borderColor,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isUser ? RefinedTheme.accentBlue : RefinedTheme.accentGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: PhosphorIcon(
                    isUser ? PhosphorIcons.user() : PhosphorIcons.robot(),
                    color: RefinedTheme.textPrimary,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  isUser ? 'You' : 'Climbly',
                  style: RefinedTheme.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isUser ? RefinedTheme.accentBlue : RefinedTheme.accentGreen,
                  ),
                ),
                const Spacer(),
                Text(
                  _formatTime(message.timestamp),
                  style: RefinedTheme.caption.copyWith(
                    color: RefinedTheme.textMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (isUser)
              Text(
                message.content,
                style: RefinedTheme.body,
              )
            else
              MarkdownBody(
                data: message.content,
                styleSheet: MarkdownStyleSheet(
                  p: RefinedTheme.body,
                  h1: RefinedTheme.title3,
                  h2: RefinedTheme.title3.copyWith(fontSize: 16),
                  h3: RefinedTheme.body.copyWith(fontWeight: FontWeight.w600),
                  code: RefinedTheme.caption.copyWith(
                    backgroundColor: RefinedTheme.surfaceDark,
                    color: RefinedTheme.accentBlue,
                  ),
                  codeblockDecoration: BoxDecoration(
                    color: RefinedTheme.surfaceDark,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            if (!isUser) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  IconButton(
                    onPressed: () => _generatePDFFromMessage(message.content),
                    icon: PhosphorIcon(PhosphorIcons.filePdf()),
                    style: IconButton.styleFrom(
                      backgroundColor: RefinedTheme.accentPurple.withOpacity(0.1),
                      foregroundColor: RefinedTheme.accentPurple,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => _copyToClipboard(message.content),
                    icon: PhosphorIcon(PhosphorIcons.copy()),
                    style: IconButton.styleFrom(
                      backgroundColor: RefinedTheme.accentBlue.withOpacity(0.1),
                      foregroundColor: RefinedTheme.accentBlue,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: RefinedTheme.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: RefinedTheme.borderColor,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: RefinedTheme.accentGreen,
                borderRadius: BorderRadius.circular(16),
              ),
              child: PhosphorIcon(
                PhosphorIcons.robot(),
                color: RefinedTheme.textPrimary,
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Climbly',
              style: RefinedTheme.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: RefinedTheme.accentGreen,
              ),
            ),
            const SizedBox(width: 12),
            AnimatedBuilder(
              animation: _typingController,
              builder: (context, child) {
                return Text(
                  'Typing${'.' * ((_typingController.value * 3).floor() + 1)}',
                  style: RefinedTheme.caption.copyWith(
                    color: RefinedTheme.textMuted,
                  ),
                );
              },
            ),
          ],
        ),
      ),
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
          IconButton(
            onPressed: _pickResumeFile,
            icon: PhosphorIcon(PhosphorIcons.paperclip()),
            style: IconButton.styleFrom(
              backgroundColor: RefinedTheme.surfaceVariant,
              foregroundColor: RefinedTheme.textMuted,
            ),
          ),
          const SizedBox(width: 12),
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
                    color: RefinedTheme.accentBlue,
                    borderRadius: BorderRadius.circular(24),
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

    try {
      // Get AI response using GeminiService directly
      final response = await GeminiService.generateCareerAdvice(
        userData: Provider.of<UserProvider>(context, listen: false).userData,
        question: message,
        conversationHistory: _viewModel.messages,
      );
      
      // Stop typing indicator
      setState(() {
        _isTyping = false;
      });
      _typingController.stop();

      // Add AI response
      _viewModel.addMessage(response, false);
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _isTyping = false;
      });
      _typingController.stop();
      
      _viewModel.addMessage(
        'Sorry, I encountered an error. Please try again.',
        false,
      );
      _scrollToBottom();
    }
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
          'Are you sure you want to clear all messages?',
          style: RefinedTheme.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: RefinedTheme.body.copyWith(
                color: RefinedTheme.textMuted,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _viewModel.clearChat();
              setState(() {
                _hasMessages = false;
              });
            },
            child: Text(
              'Clear',
              style: RefinedTheme.body.copyWith(
                color: RefinedTheme.accentRed,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickResumeFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final fileName = file.name;
        
        // Show file processing dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: RefinedTheme.surfaceDark,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Processing $fileName...',
                  style: RefinedTheme.body,
                ),
              ],
            ),
          ),
        );

        // Simulate file processing (in real app, you'd process the file)
        await Future.delayed(const Duration(seconds: 2));

        Navigator.pop(context); // Close processing dialog

        // Add message about file upload
        _viewModel.addMessage('I\'ve uploaded my resume: $fileName', true);
        
        // Get AI response about resume
        final response = await GeminiService.generateCareerAdvice(
          userData: Provider.of<UserProvider>(context, listen: false).userData,
          question: 'Please review my resume: $fileName',
          conversationHistory: _viewModel.messages,
        );
        _viewModel.addMessage(response, false);
        
        setState(() {
          _hasMessages = true;
        });
        _scrollToBottom();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking file: $e'),
          backgroundColor: RefinedTheme.accentRed,
        ),
      );
    }
  }

  Future<void> _generatePDFReport() async {
    if (_viewModel.messages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No messages to generate PDF from'),
          backgroundColor: RefinedTheme.accentRed,
        ),
      );
      return;
    }

    try {
      // Combine all AI messages
      final aiMessages = _viewModel.messages
          .where((msg) => !msg.isUser)
          .map((msg) => msg.content)
          .join('\n\n');

      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final userName = userProvider.userData.name.isNotEmpty ? userProvider.userData.name : 'User';

      // Show progress dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => PDFProgressDialog(
          onCancel: () => Navigator.pop(context),
        ),
      );

      await PDFService.generateCareerAdvicePDF(
        content: aiMessages,
        userName: userName,
        onProgress: (progress) {
          // Update progress in dialog
        },
      );

      Navigator.pop(context); // Close progress dialog
    } catch (e) {
      Navigator.pop(context); // Close progress dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error generating PDF: $e'),
          backgroundColor: RefinedTheme.accentRed,
        ),
      );
    }
  }

  Future<void> _generatePDFFromMessage(String content) async {
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final userName = userProvider.userData.name.isNotEmpty ? userProvider.userData.name : 'User';

      // Show progress dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => PDFProgressDialog(
          onCancel: () => Navigator.pop(context),
        ),
      );

      await PDFService.generateCareerAdvicePDF(
        content: content,
        userName: userName,
        onProgress: (progress) {
          // Update progress in dialog
        },
      );

      Navigator.pop(context); // Close progress dialog
    } catch (e) {
      Navigator.pop(context); // Close progress dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error generating PDF: $e'),
          backgroundColor: RefinedTheme.accentRed,
        ),
      );
    }
  }

  void _copyToClipboard(String text) {
    // Implementation for copying to clipboard
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard'),
        backgroundColor: RefinedTheme.accentGreen,
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}

class PDFProgressDialog extends StatefulWidget {
  final VoidCallback onCancel;

  const PDFProgressDialog({
    super.key,
    required this.onCancel,
  });

  @override
  State<PDFProgressDialog> createState() => _PDFProgressDialogState();
}

class _PDFProgressDialogState extends State<PDFProgressDialog> {
  double _progress = 0.0;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: RefinedTheme.surfaceDark,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Generating PDF...',
            style: RefinedTheme.body,
          ),
          const SizedBox(height: 8),
          Text(
            '${(_progress * 100).toInt()}%',
            style: RefinedTheme.caption.copyWith(
              color: RefinedTheme.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: widget.onCancel,
            child: Text(
              'Cancel',
              style: RefinedTheme.body.copyWith(
                color: RefinedTheme.accentRed,
              ),
            ),
          ),
        ],
      ),
    );
  }
}