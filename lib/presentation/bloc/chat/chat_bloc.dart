import 'package:flutter_application_1/data/models/chat_model.dart';
import 'package:flutter_application_1/data/models/message_model.dart';
import 'package:flutter_application_1/presentation/bloc/chat/chat_event.dart';
import 'package:flutter_application_1/presentation/bloc/chat/chat_state.dart'
    show
        ChatState,
        ChatInitial,
        ChatLoading,
        ChatsLoaded,
        ChatError,
        MessagesLoaded;
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc() : super(ChatInitial()) {
    on<LoadChatsEvent>(_onLoadChats);
    on<LoadMessagesEvent>(_onLoadMessages);
    on<SendMessageEvent>(_onSendMessage);
  }

  Future<void> _onLoadChats(
    LoadChatsEvent event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading());
    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 500));
      final chats = [
        ChatModel(
          id: '1',
          name: 'Alex Johnson',
          lastMessage: 'Hey, did you see the new update',
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
          isOnline: true,
          unreadCount: 2,
          // ** FIX: Add the required parameter **
          avatarUrl: 'https://picsum.photos/seed/alex/200/200',
        ),
        ChatModel(
          id: '2',
          name: 'Sarah Lee',
          lastMessage: 'I\'ll be there around 7 PM. Looking',
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
          isOnline: false,
          isMuted: true,
          // ** FIX: Add the required parameter **
          avatarUrl: 'https://picsum.photos/seed/sarah/200/200',
        ),
      ];
      emit(ChatsLoaded(chats));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  Future<void> _onLoadMessages(
    LoadMessagesEvent event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading());
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      final messages = [
        MessageModel(
          id: '1',
          senderId: 'other',
          content: 'Hey Danny, how\'s your project coming along?',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        MessageModel(
          id: '2',
          senderId: 'me',
          content: 'It\'s going great! Just finished the core feature.',
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      ];
      emit(MessagesLoaded(messages));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<ChatState> emit,
  ) async {
    // Handle sending message
  }
}
