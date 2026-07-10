import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/animated_star_background.dart';
import 'package:stardust/core/widgets/glass_container.dart';
import 'package:stardust/features/sky_assistant/domain/entities/sky_chat_message.dart';
import 'package:stardust/features/sky_assistant/presentation/controllers/ai_chat_controller.dart';

class SkyAssistantScreen extends ConsumerStatefulWidget {
  const SkyAssistantScreen({super.key});
  @override
  ConsumerState<SkyAssistantScreen> createState() => _SkyAssistantScreenState();
}

class _SkyAssistantScreenState extends ConsumerState<SkyAssistantScreen> {
  final _text = TextEditingController(), _scroll = ScrollController();
  static const _questions = [
    'Bu gece ne görebilirim?',
    'En parlak gök cismi hangisi?',
    'Bana 10 dakikalık gözlem planı hazırla.',
    'Ay gözlem için uygun mu?',
    'Venüs şu anda görülebilir mi?',
    'ISS ne zaman geçecek?',
  ];
  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String value) {
    if (value.trim().isEmpty) return;
    _text.clear();
    ref.read(aiChatControllerProvider.notifier).send(value);
    _scrollSoon();
  }

  void _scrollSoon() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients)
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
  });

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(aiChatControllerProvider);
    ref.listen(aiChatControllerProvider, (_, __) => _scrollSoon());
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AnimatedStarBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => context.pop(),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gökyüzüne Sor',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            'Kozmik asistanına gökyüzü hakkında dilediğini sor.',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'clear')
                          ref.read(aiChatControllerProvider.notifier).clear();
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'clear',
                          child: Text('Sohbeti Temizle'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _questions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => ActionChip(
                    label: Text(_questions[i]),
                    onPressed: state.isSending
                        ? null
                        : () => _send(_questions[i]),
                    backgroundColor: AppColors.glassBackground,
                    side: BorderSide(
                      color: AppColors.glassBorder.withOpacity(.25),
                    ),
                  ),
                ),
              ),
              if (state.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: GlassContainer(
                    borderColor: AppColors.error.withOpacity(.35),
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.wifi_off_rounded,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(state.errorMessage!)),
                        TextButton(
                          onPressed: state.isSending
                              ? null
                              : () => ref
                                    .read(aiChatControllerProvider.notifier)
                                    .retry(),
                          child: const Text('Tekrar Dene'),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  controller: _scroll,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  itemCount: state.messages.length + (state.isSending ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (i == state.messages.length)
                      return const _TypingIndicator();
                    return _MessageBubble(message: state.messages[i]);
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  10 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: GlassContainer(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  borderRadius: 18,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _text,
                          minLines: 1,
                          maxLines: 5,
                          textInputAction: TextInputAction.newline,
                          decoration: const InputDecoration(
                            hintText: 'Gökyüzü hakkında bir şey sor…',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: state.isSending ? 'İsteği iptal et' : 'Gönder',
                        onPressed: state.isSending
                            ? () => ref
                                  .read(aiChatControllerProvider.notifier)
                                  .cancel()
                            : () => _send(_text.text),
                        icon: Icon(
                          state.isSending
                              ? Icons.stop_circle_rounded
                              : Icons.send_rounded,
                          color: state.isSending
                              ? AppColors.error
                              : AppColors.secondaryAccent,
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

class _MessageBubble extends StatelessWidget {
  final SkyChatMessage message;
  const _MessageBubble({required this.message});
  @override
  Widget build(BuildContext context) => Align(
    alignment: message.fromUser ? Alignment.centerRight : Alignment.centerLeft,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * .82,
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: GlassContainer(
          color: message.fromUser
              ? AppColors.primaryAccent.withOpacity(.24)
              : AppColors.glassBackground,
          borderColor: message.fromUser
              ? AppColors.primaryAccent.withOpacity(.4)
              : AppColors.secondaryAccent.withOpacity(.16),
          borderRadius: 18,
          padding: const EdgeInsets.all(14),
          child: SelectableText(
            message.text,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
        ),
      ),
    ),
  );
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();
  @override
  Widget build(BuildContext context) => const Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: GlassContainer(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text('Gökyüzü okunuyor…'),
          ],
        ),
      ),
    ),
  );
}
