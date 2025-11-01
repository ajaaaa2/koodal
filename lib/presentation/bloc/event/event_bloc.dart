// lib/presentation/bloc/event/event_bloc.dart
import 'dart:convert';
import 'package:flutter_application_1/core/services/auth_storage.dart';
import 'package:flutter_application_1/core/utils/constants.dart';
import 'package:flutter_application_1/data/models/event_model.dart';
import 'package:flutter_application_1/presentation/bloc/event/event_event.dart';
import 'package:flutter_application_1/presentation/bloc/event/event_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

// --- The mock database list has been removed ---

class EventBloc extends Bloc<EventEvent, EventState> {
  // --- ADD HTTP CLIENT AND AUTH STORAGE ---
  final http.Client _httpClient = http.Client();
  final AuthStorage _authStorage = AuthStorage();
  // ------------------------------------

  EventBloc() : super(EventInitial()) {
    on<LoadEventsEvent>(_onLoadEvents);
    on<LoadEventDetailsEvent>(_onLoadEventDetails);
    on<CreateEventEvent>(_onCreateEvent);
    on<JoinEventEvent>(_onJoinEvent);
  }

  // --- REPLACE _onLoadEvents ---
  Future<void> _onLoadEvents(
      LoadEventsEvent event, Emitter<EventState> emit) async {
    emit(EventLoading());
    try {
      final token = await _authStorage.getToken();
      if (token == null) return emit(EventError('Not authenticated'));

      // Pass the category as a query parameter
      final uri = Uri.parse(
          '${AppConstants.baseUrl}/events?category=${event.category}');

      final response = await _httpClient.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final events =
            data.map((json) => EventModel.fromJson(json)).toList();
        emit(EventsLoaded(events));
      } else {
        emit(EventError(
            jsonDecode(response.body)['message'] ?? 'Failed to load events'));
      }
    } catch (e) {
      emit(EventError(e.toString()));
    }
  }

  // --- REPLACE _onLoadEventDetails ---
  Future<void> _onLoadEventDetails(
      LoadEventDetailsEvent event, Emitter<EventState> emit) async {
    emit(EventLoading());
    try {
      final token = await _authStorage.getToken();
      if (token == null) return emit(EventError('Not authenticated'));

      final response = await _httpClient.get(
        Uri.parse('${AppConstants.baseUrl}/events/${event.eventId}'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final eventModel = EventModel.fromJson(data);
        emit(EventDetailsLoaded(eventModel));
      } else {
        emit(EventError(
            jsonDecode(response.body)['message'] ?? 'Event not found'));
      }
    } catch (e) {
      emit(EventError(e.toString()));
    }
  }

  // --- REPLACE _onCreateEvent ---
  Future<void> _onCreateEvent(
      CreateEventEvent event, Emitter<EventState> emit) async {
    emit(EventLoading());
    try {
      final token = await _authStorage.getToken();
      if (token == null) return emit(EventError('Not authenticated'));

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${AppConstants.baseUrl}/events'),
      );

      request.headers.addAll({'Authorization': 'Bearer $token'});

      // Add text fields
      request.fields['title'] = event.event.title;
      request.fields['description'] = event.event.description;
      request.fields['location'] = event.event.location;
      request.fields['date'] = event.event.dateTime.toIso8601String();
      request.fields['categories'] =
          jsonEncode(event.event.categories); // Send as JSON string

      // Add image file
      if (event.event.imageUrl != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'media', // Matches the backend route
            event.event.imageUrl!, // This is the file path from the image picker
            contentType: MediaType('image', 'jpeg'), // Adjust as needed
          ),
        );
      }

      final response = await request.send();

      if (response.statusCode == 201) {
        emit(EventCreated());
        // The listener in create_event_page.dart will handle popping the page.
      } else {
        final responseBody = await response.stream.bytesToString();
        emit(EventError(
            jsonDecode(responseBody)['message'] ?? 'Failed to create event'));
      }
    } catch (e) {
      emit(EventError(e.toString()));
    }
  }

  // --- REPLACE _onJoinEvent ---
  Future<void> _onJoinEvent(
      JoinEventEvent event, Emitter<EventState> emit) async {
    try {
      final token = await _authStorage.getToken();
      if (token == null) return emit(EventError('Not authenticated'));

      final response = await _httpClient.post(
        Uri.parse('${AppConstants.baseUrl}/events/${event.eventId}/join'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        emit(EventJoined());
      } else {
        emit(EventError(
            jsonDecode(response.body)['message'] ?? 'Failed to join event'));
      }
    } catch (e) {
      emit(EventError(e.toString()));
    }
  }
}