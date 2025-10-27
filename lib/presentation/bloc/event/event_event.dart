import 'package:equatable/equatable.dart';
import 'package:flutter_application_1/data/models/event_model.dart';

// 1. Make the base class extend Equatable
abstract class EventEvent extends Equatable {
  const EventEvent();

  @override
  List<Object?> get props => [];
}

// 2. Update LoadEventsEvent to accept the category
class LoadEventsEvent extends EventEvent {
  final String category;

  // Add the category to the constructor with a default value
  const LoadEventsEvent({this.category = 'All'});

  // Add it to props so BLoC can differentiate between events
  @override
  List<Object?> get props => [category];
}

// 3. Update the other events to use Equatable
class LoadEventDetailsEvent extends EventEvent {
  final String eventId;

  const LoadEventDetailsEvent(this.eventId);

  @override
  List<Object?> get props => [eventId];
}

class CreateEventEvent extends EventEvent {
  final EventModel event;

  const CreateEventEvent(this.event);

  @override
  List<Object?> get props => [event];
}

class JoinEventEvent extends EventEvent {
  final String eventId;

  const JoinEventEvent(this.eventId);

  @override
  List<Object?> get props => [eventId];
}
