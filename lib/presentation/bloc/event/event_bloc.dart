import 'package:flutter_application_1/data/models/event_model.dart';
import 'package:flutter_application_1/presentation/bloc/event/event_event.dart';
import 'package:flutter_application_1/presentation/bloc/event/event_state.dart'
    show
        EventState,
        EventLoading,
        EventInitial,
        EventsLoaded,
        EventError,
        EventDetailsLoaded,
        EventCreated,
        EventJoined;
import 'package:flutter_bloc/flutter_bloc.dart';

// --- This is our mock database ---
// We define the full list of events *outside* the handler
final _allEvents = [
  EventModel(
    id: '1',
    title: 'Companio\'s Virtual Tech Summit',
    description: 'Join us for an exciting tech summit',
    dateTime: DateTime(2023, 12, 15, 21, 0),
    location: 'Online Event',
    organizer: 'Companio AI Group',
    categories: ['Tech', 'AI'], // Added 'AI'
    attendeesCount: 120,
  ),
  EventModel(
    id: '2',
    title: 'Neon Clash Gaming Championship',
    description: 'Epic gaming tournament',
    dateTime: DateTime(2024, 1, 20, 19, 0),
    location: 'Pixel Arcade',
    organizer: 'PixelPlay Community',
    categories: ['Gaming'],
    attendeesCount: 85,
  ),
  EventModel(
    id: '3',
    title: 'Outdoor Adventure Meetup',
    description: 'Hiking, camping, and more.',
    dateTime: DateTime(2024, 2, 10, 9, 0),
    location: 'Mountain View Park',
    organizer: 'Trailblazers Club',
    categories: ['Outdoor'],
    attendeesCount: 45,
  ),
  EventModel(
    id: '4',
    title: 'Indie Music Fest',
    description: 'Live performances from local bands.',
    dateTime: DateTime(2024, 1, 25, 18, 0),
    location: 'The Sound Stage',
    organizer: 'LocalVibes Prod.',
    categories: ['Music'],
    attendeesCount: 200,
  ),
  EventModel(
    id: '5',
    title: 'Modern Art Exhibition',
    description: 'Featuring works from emerging artists.',
    dateTime: DateTime(2024, 2, 1, 11, 0),
    location: 'The Gallery',
    organizer: 'Creative Collective',
    categories: ['Art'],
    attendeesCount: 75,
  ),
];
// --- End of mock database ---

class EventBloc extends Bloc<EventEvent, EventState> {
  EventBloc() : super(EventInitial()) {
    on<LoadEventsEvent>(_onLoadEvents); // <-- We will fix this one
    on<LoadEventDetailsEvent>(_onLoadEventDetails);
    on<CreateEventEvent>(_onCreateEvent);
    on<JoinEventEvent>(_onJoinEvent);
  }

  // --- THIS IS THE FIXED FUNCTION ---
  Future<void> _onLoadEvents(
      LoadEventsEvent event, Emitter<EventState> emit) async {
    emit(EventLoading());
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      // 1. Get the category from the event
      final category = event.category;

      // 2. Filter the master list
      List<EventModel> filteredEvents;
      if (category == 'All') {
        // If 'All', return the whole list
        filteredEvents = _allEvents;
      } else {
        // Otherwise, filter the list
        filteredEvents = _allEvents
            .where((eventModel) => eventModel.categories.contains(category))
            .toList();
      }

      // 3. Emit the *filtered* list
      emit(EventsLoaded(filteredEvents));
    } catch (e) {
      emit(EventError(e.toString()));
    }
  }
  // --- END OF FIX ---

  Future<void> _onLoadEventDetails(
      LoadEventDetailsEvent event, Emitter<EventState> emit) async {
    emit(EventLoading());
    try {
      // Find the event from our master list or use a default
      final eventModel = _allEvents.firstWhere(
        (e) => e.id == event.eventId,
        orElse: () => EventModel(
          id: event.eventId,
          title: 'Event Not Found',
          description: 'Could not find details for this event.',
          dateTime: DateTime.now(),
          location: 'Unknown',
          organizer: 'Unknown',
          categories: [],
          attendeesCount: 0,
        ),
      );
      emit(EventDetailsLoaded(eventModel));
    } catch (e) {
      emit(EventError(e.toString()));
    }
  }

  Future<void> _onCreateEvent(
      CreateEventEvent event, Emitter<EventState> emit) async {
    emit(EventLoading());
    try {
      await Future.delayed(const Duration(seconds: 1));
      // In a real app, you'd add 'event.eventModel' to your database
      emit(EventCreated());
    } catch (e) {
      emit(EventError(e.toString()));
    }
  }

  Future<void> _onJoinEvent(
      JoinEventEvent event, Emitter<EventState> emit) async {
    try {
      // No loading state needed, this can be optimistic
      await Future.delayed(const Duration(milliseconds: 500));
      // In a real app, you'd update the event in the database
      emit(EventJoined());
    } catch (e) {
      emit(EventError(e.toString()));
    }
  }
}