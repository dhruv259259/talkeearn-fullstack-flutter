part of 'chat_bloc.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class LoadChat extends ChatEvent {
  final String sessionId;
  const LoadChat(this.sessionId);

  @override
  List<Object?> get props => [sessionId];
}

class SendMessageRequested extends ChatEvent {
  final String content;
  const SendMessageRequested(this.content);

  @override
  List<Object?> get props => [content];
}

class MessageReceived extends ChatEvent {
  final MessageEntity message;
  const MessageReceived(this.message);

  @override
  List<Object?> get props => [message];
}

class MessageStatusUpdated extends ChatEvent {
  final String messageId;
  final MessageStatus status;
  const MessageStatusUpdated(this.messageId, this.status);

  @override
  List<Object?> get props => [messageId, status];
}

class MessageRejected extends ChatEvent {
  final String reason;
  const MessageRejected(this.reason);

  @override
  List<Object?> get props => [reason];
}
