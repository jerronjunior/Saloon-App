import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/luxury_3d_widgets.dart';
import '../../../data/models/salon_models.dart';
import '../../../shared/providers/app_providers.dart';

class BeautyAssistantScreen extends ConsumerStatefulWidget {
  const BeautyAssistantScreen({super.key});

  @override
  ConsumerState<BeautyAssistantScreen> createState() => _BeautyAssistantScreenState();
}

class _BeautyAssistantScreenState extends ConsumerState<BeautyAssistantScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _typing = false;

  final List<ChatMessage> _messages = [
    ChatMessage(
      id: 'welcome',
      isUser: false,
      text:
          'Hello! I am your Lumière Atelier Beauty Assistant. Ask me about our services, haircut prices, our three beauticians, salon opening hours, or style suggestions.',
      timestamp: DateTime.now(),
      quickReplies: const [
        'What haircut suits my style?',
        'What services are available?',
        'How much does a haircut cost?',
        'Which beautician is available?',
        'How can I book an appointment?',
        'What is the salon opening time?',
      ],
    ),
  ];

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _inputCtrl.text).trim();
    if (text.isEmpty || _typing) return;
    _inputCtrl.clear();

    setState(() {
      _messages.add(ChatMessage(
        id: 'u-${DateTime.now().millisecondsSinceEpoch}',
        isUser: true,
        text: text,
        timestamp: DateTime.now(),
      ));
      _typing = true;
    });
    _scrollToBottom();

    final reply = await ref.read(aiRepositoryProvider).sendAssistantMessage(text);
    if (mounted) {
      setState(() {
        _messages.add(reply);
        _typing = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 140,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final timeFmt = DateFormat('h:mm a');

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 17),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Beauty Assistant', style: TextStyle(fontSize: 17)),
                Text(
                  'Demo Concierge · Salon Catalog Grounded',
                  style: TextStyle(fontSize: 10.5, color: AppColors.cyanAccent),
                ),
              ],
            ),
          ],
        ),
      ),
      body: DarkLuxuryCanvas(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  itemCount: _messages.length + (_typing ? 1 : 0),
                  itemBuilder: (context, idx) {
                    if (_typing && idx == _messages.length) {
                      return const Align(
                        alignment: Alignment.centerLeft,
                        child: GlassPanel(
                          borderRadius: 18,
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.cyanAccent,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text('Beauty Assistant is typing...',
                                  style: TextStyle(fontSize: 12.5)),
                            ],
                          ),
                        ),
                      ).animate().fadeIn();
                    }

                    final m = _messages[idx];
                    return Column(
                      crossAxisAlignment:
                          m.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                          constraints:
                              BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                          decoration: BoxDecoration(
                            gradient: m.isUser ? AppColors.primaryGradient : AppColors.cardGradient,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(18),
                              topRight: const Radius.circular(18),
                              bottomLeft: Radius.circular(m.isUser ? 18 : 4),
                              bottomRight: Radius.circular(m.isUser ? 4 : 18),
                            ),
                            border: Border.all(
                              color: m.isUser
                                  ? Colors.white.withValues(alpha: 0.16)
                                  : AppColors.glassBorder,
                            ),
                            boxShadow: m.isUser ? AppColors.primaryGlowShadow : null,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.text,
                                style: const TextStyle(color: Colors.white, height: 1.45),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                timeFmt.format(m.timestamp),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: m.isUser ? Colors.white70 : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(duration: 240.ms).slideY(begin: 0.08),
                        if (m.suggestedServiceId != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  context.go('/booking?serviceId=${m.suggestedServiceId}'),
                              icon: const Icon(Icons.calendar_month_rounded,
                                  size: 16, color: AppColors.cyanAccent),
                              label: const Text('Book Recommended Service'),
                            ),
                          ),
                        if (m.quickReplies.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: m.quickReplies
                                  .map(
                                    (q) => ActionChip(
                                      label: Text(q, style: const TextStyle(fontSize: 11.5)),
                                      onPressed: () => _send(q),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Ask Beauty Assistant anything...',
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: _send,
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: AppColors.primaryGlowShadow,
                        ),
                        child: const Icon(Icons.send_rounded, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
