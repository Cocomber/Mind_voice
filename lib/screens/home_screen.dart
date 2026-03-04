import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isInputFocused = false;
  bool _isRecording = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _focusNode.addListener(() {
      setState(() {
        _isInputFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _onCircleTap() async {
    if (_isRecording) {
      setState(() => _isRecording = false);
      // TODO: Stop recording and process audio
      return;
    }

    setState(() => _isRecording = true);
    // TODO: Start audio recording
    // For MVP, show a snackbar
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Запись голоса будет доступна в следующей версии.\nИспользуйте текстовый ввод.'),
          backgroundColor: AppTheme.surfaceLight,
        ),
      );
      setState(() => _isRecording = false);
    }
  }

  Future<void> _sendText() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final provider = context.read<AppProvider>();
    if (!provider.hasApiKey) {
      _showApiKeyDialog();
      return;
    }

    _textController.clear();
    _focusNode.unfocus();

    final result = await provider.analyzeInput(text);
    if (mounted) {
      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Анализ завершён: ${result.moods.length} настроений, '
              '${result.emotions.length} эмоций, '
              '${result.events.length} событий',
            ),
            backgroundColor: AppTheme.surfaceLight,
          ),
        );
      } else if (provider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка: ${provider.error}'),
            backgroundColor: Colors.red.shade800,
          ),
        );
        provider.clearError();
      }
    }
  }

  void _showApiKeyDialog() {
    final keyController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('API Ключ Gemini',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Введите ваш API ключ Google Gemini для работы приложения.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: keyController,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(
                hintText: 'API ключ...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              if (keyController.text.trim().isNotEmpty) {
                context.read<AppProvider>().setApiKey(keyController.text.trim());
                Navigator.pop(ctx);
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final size = MediaQuery.of(context).size;
    final circleSize = _isInputFocused ? size.width * 0.35 : size.width * 0.55;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => _focusNode.unfocus(),
          child: Column(
            children: [
              // Top bar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Mind Voice',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings_outlined,
                          color: AppTheme.textSecondary),
                      onPressed: _showApiKeyDialog,
                    ),
                  ],
                ),
              ),

              // Circle area
              Expanded(
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    child: GestureDetector(
                      onTap: provider.isLoading ? null : _onCircleTap,
                      child: _PulseBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Container(
                            width: circleSize,
                            height: circleSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: provider.isLoading
                                  ? AppTheme.accent.withOpacity(0.3)
                                  : _isRecording
                                      ? Colors.red.withOpacity(0.3)
                                      : AppTheme.accent.withOpacity(0.08),
                              boxShadow: [
                                BoxShadow(
                                  color: provider.isLoading
                                      ? AppTheme.accent.withOpacity(0.2)
                                      : _isRecording
                                          ? Colors.red.withOpacity(0.3)
                                          : AppTheme.accent.withOpacity(
                                              0.15 *
                                                  _pulseAnimation.value),
                                  blurRadius: 60 * _pulseAnimation.value,
                                  spreadRadius: 20 * _pulseAnimation.value,
                                ),
                                BoxShadow(
                                  color: AppTheme.accent.withOpacity(0.1),
                                  blurRadius: 120,
                                  spreadRadius: 40,
                                ),
                              ],
                            ),
                            child: Center(
                              child: provider.isLoading
                                  ? const SizedBox(
                                      width: 40,
                                      height: 40,
                                      child: CircularProgressIndicator(
                                        color: AppTheme.accent,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(
                                      _isRecording
                                          ? Icons.stop_rounded
                                          : Icons.mic_none_rounded,
                                      size: circleSize * 0.3,
                                      color: _isRecording
                                          ? Colors.red.shade300
                                          : AppTheme.accent.withOpacity(0.6),
                                    ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),

              // Subtitle
              AnimatedOpacity(
                opacity: _isInputFocused ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Расскажите, как вы себя чувствуете',
                    style: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),

              // Text input
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                padding: EdgeInsets.fromLTRB(
                    16, 0, 16, _isInputFocused ? 8 : 16),
                child: Container(
                  constraints: BoxConstraints(
                    maxHeight: _isInputFocused ? 200 : 56,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          focusNode: _focusNode,
                          maxLines: _isInputFocused ? 6 : 1,
                          minLines: 1,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Или напишите текстом...',
                            suffixIcon: _textController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.send_rounded,
                                        color: AppTheme.accent),
                                    onPressed:
                                        provider.isLoading ? null : _sendText,
                                  )
                                : null,
                          ),
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) => _sendText(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulseBuilder extends AnimatedWidget {
  final Widget Function(BuildContext context, Widget? child) builder;
  final Widget? child;

  const _PulseBuilder({
    required Animation<double> animation,
    required this.builder,
    this.child,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    return builder(context, child);
  }
}
