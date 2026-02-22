import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/message_entity.dart';
import '../../domain/usecases/get_chat_history.dart';
import '../../domain/usecases/listen_to_messages.dart';
import '../../domain/usecases/send_message.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final GetChatHistory _getChatHistory;
  final SendMessage _sendMessage;
  final ListenToMessages _listenToMessages;
  
  StreamSubscription? _messageSubscription;
  String? _currentSessionId;
  final _uuid = const Uuid();

  ChatBloc({
    required GetChatHistory getChatHistory,
    required SendMessage sendMessage,
    required ListenToMessages listenToMessages,
  })  : _getChatHistory = getChatHistory,
        _sendMessage = sendMessage,
        _listenToMessages = listenToMessages,
        super(const ChatInitial()) {
    on<LoadChat>(_onLoadChat);
    on<SendMessageRequested>(_onSendMessage);
    on<MessageReceived>(_onMessageReceived);
    on<MessageStatusUpdated>(_onStatusUpdated);
    on<MessageRejected>(_onMessageRejected);
  }

  Future<void> _onLoadChat(LoadChat event, Emitter<ChatState> emit) async {
    _currentSessionId = event.sessionId;
    emit(const ChatLoading());
    
    final result = await _getChatHistory(event.sessionId);
    
    result.fold(
      (failure) => emit(ChatError(failure.message)),
      (messages) {
        emit(ChatLoaded(messages: messages.reversed.toList()));
        
        _messageSubscription?.cancel();
        _messageSubscription = _listenToMessages(event.sessionId).listen((message) {
          add(MessageReceived(message));
        });
      },
    );
  }

  Future<void> _onSendMessage(SendMessageRequested event, Emitter<ChatState> emit) async {
    final currentState = state;
    if (currentState is ChatLoaded && _currentSessionId != null) {
      final tempId = _uuid.v4();
      final message = MessageEntity(
        id: tempId,
        sessionId: _currentSessionId!,
        senderId: 'me', // Real implementation would get this from Auth
        receiverId: 'target', // Session details would have this
        content: event.content,
        timestamp: DateTime.now(),
        status: MessageStatus.sent,
        idempotencyKey: _uuid.v4(),
      );

      // Optimistic update
      final updatedMessages = [message, ...currentState.messages];
      emit(currentState.copyWith(messages: updatedMessages, isSending: true));

      final result = await _sendMessage(message);
      
      result.fold(
        (failure) {
          // Handle error (e.g., mark message as failed)
          final failedMessages = currentState.messages.map((m) {
            if (m.id == tempId) return _markFailed(m);
            return m;
          }).toList();
          emit(currentState.copyWith(messages: failedMessages, isSending: false));
        },
        (_) => emit(currentState.copyWith(isSending: false)),
      );
    }
  }

  void _onMessageReceived(MessageReceived event, Emitter<ChatState> emit) {
    final currentState = state;
    if (currentState is ChatLoaded) {
      // Check for duplicates via idempotency key if it exists
      final isDuplicate = currentState.messages.any((m) => 
        m.id == event.message.id || 
        (m.idempotencyKey != null && m.idempotencyKey == event.message.idempotencyKey)
      );
      
      if (!isDuplicate) {
        final updatedMessages = [event.message, ...currentState.messages];
        emit(currentState.copyWith(messages: updatedMessages));
      } else {
        // If it was an optimistic message, update it with server confirmed data
        final updatedMessages = currentState.messages.map((m) {
          if (m.idempotencyKey == event.message.idempotencyKey) {
            return event.message;
          }
          return m;
        }).toList();
        emit(currentState.copyWith(messages: updatedMessages));
      }
    }
  }

  void _onStatusUpdated(MessageStatusUpdated event, Emitter<ChatState> emit) {
    final currentState = state;
    if (currentState is ChatLoaded) {
      final updatedMessages = currentState.messages.map((m) {
        if (m.id == event.messageId) {
          return _updateStatus(m, event.status);
        }
        return m;
      }).toList();
      emit(currentState.copyWith(messages: updatedMessages));
    }
  }

  void _onMessageRejected(MessageRejected event, Emitter<ChatState> emit) {
    final currentState = state;
    if (currentState is ChatLoaded) {
      emit(ChatInsufficientBalance(
        messages: currentState.messages,
        message: event.reason,
      ));
    }
  }

  MessageEntity _markFailed(MessageEntity m) {
    return MessageEntity(
      id: m.id,
      sessionId: m.sessionId,
      senderId: m.senderId,
      receiverId: m.receiverId,
      content: m.content,
      timestamp: m.timestamp,
      status: MessageStatus.failed,
      idempotencyKey: m.idempotencyKey,
    );
  }

  MessageEntity _updateStatus(MessageEntity m, MessageStatus status) {
    return MessageEntity(
      id: m.id,
      sessionId: m.sessionId,
      senderId: m.senderId,
      receiverId: m.receiverId,
      content: m.content,
      timestamp: m.timestamp,
      status: status,
      idempotencyKey: m.idempotencyKey,
    );
  }

  @override
  Future<void> close() {
    _messageSubscription?.cancel();
    return super.close();
  }
}
