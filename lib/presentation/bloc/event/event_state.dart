import 'package:flutter_application_1/data/models/event_model.dart';

abstract class EventState {}

class EventInitial extends EventState {}

class EventLoading extends EventState {}

class EventsLoaded extends EventState {
  final List<EventModel> events;
  EventsLoaded(this.events);
}

class EventDetailsLoaded extends EventState {
  final EventModel event;
  EventDetailsLoaded(this.event);
}

class EventCreated extends EventState {}

class EventJoined extends EventState {}

class EventError extends EventState {
  final String message;
  EventError(this.message);
}
