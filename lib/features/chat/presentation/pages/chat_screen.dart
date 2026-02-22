import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../billing/presentation/bloc/wallet_bloc.dart';
import '../bloc/chat_bloc.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  final String sessionId;
  final String hostName;

  const ChatScreen({
    super.key,
    required this.sessionId,
    required this.hostName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<ChatBloc>().add(LoadChat(widget.sessionId));
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final content = _messageController.text.trim();
    if (content.isNotEmpty) {
      context.read<ChatBloc>().add(SendMessageRequested(content));
      _messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChatBloc, ChatState>(
      listener: (context, state) {
        if (state is ChatInsufficientBalance) {
          _showTopUpPrompt(state.message);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.hostName, style: AppTextStyles.titleMedium),
              Text('Online', style: AppTextStyles.labelSmall.copyWith(color: AppColors.success)),
            ],
          ),
          actions: [
            BlocBuilder<WalletBloc, WalletState>(
              builder: (context, state) {
                final balance = state is WalletLoaded ? state.wallet.balance : 0;
                return Container(
                  margin: const EdgeInsets.only(right: 16),
                  alignment: Alignment.center,
                  child: Chip(
                    label: Text('${balance.toStringAsFixed(0)} ¢'),
                    backgroundColor: AppColors.backgroundCard,
                    labelStyle: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<ChatBloc, ChatState>(
                builder: (context, state) {
                  if (state is ChatLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is ChatError) {
                    return Center(child: Text(state.message));
                  }
                  if (state is ChatLoaded || state is ChatInsufficientBalance) {
                    final messages = state is ChatLoaded 
                        ? state.messages 
                        : (state as ChatInsufficientBalance).messages;
                    // Note: In real app, we'd handle the 'state as ChatLoaded' better, 
                    // but for this flow we need access to messages even in error states if possible.
                    
                    if (messages.isEmpty) {
                      return const Center(child: Text('Say hi to start the conversation!'));
                    }

                    return ListView.builder(
                      controller: _scrollController,
                      reverse: true,
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        return MessageBubble(
                          message: message,
                          isMe: message.senderId == 'me',
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Type a message...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: AppColors.backgroundDark,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          BlocBuilder<ChatBloc, ChatState>(
            builder: (context, state) {
              final isSending = state is ChatLoaded && state.isSending;
              return CircleAvatar(
                backgroundColor: AppColors.primary,
                radius: 24,
                child: IconButton(
                  icon: isSending 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.send, color: Colors.white),
                  onPressed: isSending ? null : _sendMessage,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showTopUpPrompt(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Low Balance'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.push('${RouteNames.callerShell}/${RouteNames.callerWallet}');
            },
            child: const Text('Purchase Credits'),
          ),
        ],
      ),
    );
  }
}
