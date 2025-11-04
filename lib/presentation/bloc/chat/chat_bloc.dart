// lib/presentation/bloc/chat/chat_bloc.dart
import 'dart:async'; // <-- ADD
import 'dart:convert'; // <-- ADD
import 'package:flutter_application_1/core/services/auth_storage.dart'; // <-- ADD
import 'package:flutter_application_1/core/utils/constants.dart'; // <-- ADD
import 'package:flutter_application_1/data/models/chat_model.dart';
import 'package:flutter_application_1/data/models/message_model.dart';
import 'package:flutter_application_1/presentation/bloc/chat/chat_event.dart';
import 'package:flutter_application_1/presentation/bloc/chat/chat_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http; // <-- ADD
import 'package:socket_io_client/socket_io_client.dart' as io; // <-- ADD
import 'package:uuid/uuid.dart'; // --- FIX: ADD UUID IMPORT ---

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  // --- ADD HTTP AND AUTH ---
  final http.Client _httpClient = http.Client();
  final AuthStorage _authStorage = AuthStorage();
  String? _currentUserId;

  // --- ADD SOCKET.IO ---
  io.Socket? _socket;
  StreamSubscription? _messageSubscription;

  // --- FIX: ADD UUID INSTANCE ---
  final Uuid _uuid = Uuid();

  ChatBloc() : super(ChatInitial()) {
    on<LoadChatsEvent>(_onLoadChats);
    on<LoadMessagesEvent>(_onLoadMessages);
    on<SendMessageEvent>(_onSendMessage);
    // --- ADD NEW INTERNAL EVENTS FOR SOCKET ---
    on<_ReceiveMessageEvent>(_onReceiveMessage);
    on<_SocketConnectEvent>(_onSocketConnect);

    // Trigger socket connection
    add(_SocketConnectEvent());
  }

  // --- NEW: INITIALIZE SOCKET CONNECTION ---
  Future<void> _onSocketConnect(
    _SocketConnectEvent event,
    Emitter<ChatState> emit,
  ) async {
    _currentUserId = await _authStorage.getUserId();
    if (_currentUserId == null) return; // Not logged in

    // Disconnect previous socket if exists
    _socket?.dispose();
    _messageSubscription?.cancel();

    // Create new socket connection
    _socket = io.io(
      AppConstants.baseUrl.replaceAll('/api', ''), // Connect to base URL
      io.OptionBuilder()
          .setTransports(['websocket']) // Use WebSocket
          .disableAutoConnect()
          .build(),
    );

    // Listen for new messages
    _socket!.on('receiveMessage', (data) {
      if (data != null) {
        add(_ReceiveMessageEvent(data));
      }
    });

    _socket!.onConnect((_) {
      print('Socket connected');
      // Tell server we are online
      _socket!.emit('userOnline', _currentUserId);
    });

    _socket!.onDisconnect((_) => print('Socket disconnected'));
    _socket!.onError((data) => print('Socket error: $data'));

    _socket!.connect();
  }

  // --- REPLACE _onLoadChats ---
  Future<void> _onLoadChats(
    LoadChatsEvent event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading());
    try {
      final token = await _authStorage.getToken();
      if (token == null) return emit(ChatError('Not authenticated'));

      final response = await _httpClient.get(
        Uri.parse('${AppConstants.baseUrl}/chat/conversations'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final chats = data.map((json) => ChatModel.fromJson(json)).toList();
        emit(ChatsLoaded(chats));
      } else {
        emit(
          ChatError(
            jsonDecode(response.body)['message'] ?? 'Failed to load chats',
          ),
        );
      }
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  // --- REPLACE _onLoadMessages ---
  Future<void> _onLoadMessages(
    LoadMessagesEvent event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading());
    try {
      final token = await _authStorage.getToken();
      final userId = await _authStorage.getUserId();
      if (token == null || userId == null) {
        return emit(ChatError('Not authenticated'));
      }
      _currentUserId = userId; // Ensure current user ID is set

      final response = await _httpClient.get(
        Uri.parse('${AppConstants.baseUrl}/chat/${event.chatId}'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final messages = data
            .map((json) => MessageModel.fromJson(json, _currentUserId!))
            .toList();

        // --- JOIN THE SOCKET ROOM ---
        _socket?.emit('joinRoom', {
          'senderId': _currentUserId,
          'receiverId': event.chatId,
        });

        emit(MessagesLoaded(messages));
      } else {
        emit(
          ChatError(
            jsonDecode(response.body)['message'] ?? 'Failed to load messages',
          ),
        );
      }
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  // --- REPLACE _onSendMessage ---
  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<ChatState> emit,
  ) async {
    if (_socket == null || _currentUserId == null) {
      // Socket not ready, handle error
      return;
    }

    final currentState = state;
    if (currentState is MessagesLoaded) {
      // --- FIX: Create a unique client-side ID ---
      final String clientMsgId = _uuid.v4();
      
      // Create optimistic message
      final optimisticMessage = MessageModel(
        id: clientMsgId, // Use client ID as temporary ID
        clientMsgId: clientMsgId, // Store the unique ID
        senderId: 'me', // 'me' is our local ID
        content: event.content,
        timestamp: DateTime.now(),
        isSent: false, // Mark as not sent yet
      );
      // --- END OF FIX ---

      // Emit optimistic state
      final updatedMessages = List<MessageModel>.from(currentState.messages)
        ..add(optimisticMessage);
      emit(MessagesLoaded(updatedMessages));

      // --- SEND VIA SOCKET ---
      _socket!.emit('sendMessage', {
        'senderId': int.parse(_currentUserId!),
        'receiverId': int.parse(event.chatId),
        'content': event.content,
        'clientMsgId': clientMsgId, // --- FIX: Send the unique ID to the server ---
      });
      // The server will save it and broadcast 'receiveMessage'
      // which our _onReceiveMessage handler will catch.
    }
  }

  // --- NEW: HANDLE INCOMING SOCKET MESSAGES ---
  Future<void> _onReceiveMessage(
    _ReceiveMessageEvent event,
    Emitter<ChatState> emit,
  ) async {
    final currentState = state;
    if (currentState is MessagesLoaded && _currentUserId != null) {
      // --- FIX: Get the clientMsgId from the server's response ---
      // (This requires your backend to echo the clientMsgId it received)
      final String? clientMsgId = event.messageData['clientMsgId'];

      final newMessage = MessageModel.fromJson(
        event.messageData,
        _currentUserId!,
      );
      
      // --- FIX: Find the optimistic message by its unique client ID ---
      final int optimisticIndex = currentState.messages.indexWhere(
        (msg) => msg.clientMsgId == clientMsgId && msg.senderId == 'me' && !msg.isSent
      );

      if (clientMsgId != null && optimisticIndex != -1) {
        // --- FIX: We found the optimistic message, replace it with the real one ---
        final updatedMessages = List<MessageModel>.from(currentState.messages);
        
        // Update the message in-place with the real ID and timestamp from the server
        updatedMessages[optimisticIndex] = MessageModel(
          id: newMessage.id, // Use real server ID
          senderId: 'me',
          content: newMessage.content,
          timestamp: newMessage.timestamp, // Use real server timestamp
          isSent: true, // Mark as sent
          clientMsgId: clientMsgId, // Keep the client ID for reference
        );
        emit(MessagesLoaded(updatedMessages));
        
      } else if (newMessage.senderId == 'other') {
        // It's a new message from the other person
        // Check for duplicates just in case
        final bool alreadyExists = currentState.messages.any((msg) => msg.id == newMessage.id);
        if (!alreadyExists) {
          final updatedMessages = List<MessageModel>.from(currentState.messages)
            ..add(newMessage);
          emit(MessagesLoaded(updatedMessages));
        }
      }
    }
  }


  // --- NEW: CLEAN UP SOCKET ON CLOSE ---
  @override
  Future<void> close() {
    _socket?.dispose();
    _messageSubscription?.cancel();
    return super.close();
  }
}

// --- NEW: INTERNAL EVENTS FOR SOCKET ---
class _SocketConnectEvent extends ChatEvent {}

class _ReceiveMessageEvent extends ChatEvent {
  final Map<String, dynamic> messageData;
  _ReceiveMessageEvent(this.messageData);
}