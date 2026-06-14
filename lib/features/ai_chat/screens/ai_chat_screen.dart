import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';

class _Message {
  final String text;
  final bool isUser;
  _Message({required this.text, required this.isUser});
}

final _conversationIdProvider = StateProvider<String?>((ref) => null);
final _messagesProvider = StateProvider<List<_Message>>((ref) => [
  _Message(text: "Ahlan! I'm your AI assistant. What are you looking for? 🏠", isUser: false),
]);

class AiChatScreen extends ConsumerStatefulWidget {
  const AiChatScreen({super.key});
  @override ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  bool _sending = false;

  @override void dispose() { _ctrl.dispose(); _scroll.dispose(); super.dispose(); }

  void _scrollBottom() => Future.delayed(const Duration(milliseconds: 100), () {
    if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  });

  Future<void> _send([String? override]) async {
    final text = (override ?? _ctrl.text).trim();
    if (text.isEmpty || _sending) return;
    _ctrl.clear();
    final api = ref.read(apiClientProvider);
    final convId = ref.read(_conversationIdProvider);
    ref.read(_messagesProvider.notifier).update((m) => [...m, _Message(text: text, isUser: true)]);
    setState(() => _sending = true);
    _scrollBottom();
    try {
      final body = <String, dynamic>{'message': text};
      if (convId != null) body['conversation_id'] = convId;
      final resp = await api.dio.post(ApiEndpoints.aiChat, data: body);
      if (resp.data['success'] == true) {
        final data = resp.data['data'];
        ref.read(_conversationIdProvider.notifier).state = data['conversation_id'];
        ref.read(_messagesProvider.notifier).update((m) => [...m, _Message(text: data['reply'] ?? '', isUser: false)]);
      } else {
        ref.read(_messagesProvider.notifier).update((m) => [...m, _Message(text: 'Sorry, something went wrong.', isUser: false)]);
      }
    } catch (_) {
      ref.read(_messagesProvider.notifier).update((m) => [...m, _Message(text: 'Network error. Please try again.', isUser: false)]);
    } finally { if (mounted) setState(() => _sending = false); _scrollBottom(); }
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(_messagesProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: () => context.pop()),
        title: Row(children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(9)), child: const Icon(Icons.auto_awesome, color: Colors.white, size: 19)),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text(AppStrings.aiAssistant, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            Row(children: [Container(width: 7, height: 7, decoration: const BoxDecoration(color: AppColors.aiBadge, shape: BoxShape.circle)), const SizedBox(width: 4), const Text(AppStrings.aiOnline, style: TextStyle(fontSize: 11, color: AppColors.aiBadge))]),
          ]),
        ]), titleSpacing: 0,
      ),
      body: Column(children: [
        Expanded(child: ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.all(16),
          itemCount: messages.length + (_sending ? 1 : 0),
          itemBuilder: (_, i) {
            if (i == messages.length) return _buildTyping();
            final m = messages[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: m.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!m.isUser) ...[Container(width: 32, height: 32, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16)), const SizedBox(width: 8)],
                  Flexible(child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: m.isUser ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: m.isUser ? null : Border.all(color: AppColors.border),
                    ),
                    child: Text(m.text, style: TextStyle(color: m.isUser ? Colors.white : AppColors.textPrimary, fontSize: 14, height: 1.4)),
                  )),
                ],
              ).animate(delay: const Duration(milliseconds: 50)).fadeIn().slideY(begin: 0.1),
            );
          },
        )),
        // Quick chips
        if (messages.length == 1)
          SizedBox(height: 44, child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: ['3-bed Cairo', 'Under 3M EGP', 'Villas New Cairo'].map((q) => GestureDetector(
              onTap: () => _send(q),
              child: Container(margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(color: AppColors.surfaceSecondary, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
                  child: Text(q, style: const TextStyle(fontSize: 12))),
            )).toList(),
          )),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          color: AppColors.surface,
          child: Row(children: [
            Expanded(child: TextField(
              controller: _ctrl,
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(
                hintText: AppStrings.askAnything,
                hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
                filled: true, fillColor: AppColors.background,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            )),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => _send(),
              child: Container(width: 44, height: 44,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: _sending
                    ? const Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)))
                    : const Icon(Icons.send, color: Colors.white, size: 20)),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _buildTyping() => Row(children: [
    Container(width: 32, height: 32, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16)),
    const SizedBox(width: 8),
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Row(mainAxisSize: MainAxisSize.min, children: List.generate(3, (i) => Container(margin: const EdgeInsets.symmetric(horizontal: 2), width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.textHint)))),
    ),
  ]);
}
