// lib/presentation/bloc/discover/discover_event.dart
import 'package:equatable/equatable.dart';

abstract class DiscoverEvent extends Equatable {
  const DiscoverEvent();

  @override
  List<Object> get props => [];
}

class SearchUsersEvent extends DiscoverEvent {
  final String query;
  const SearchUsersEvent(this.query);

  @override
  List<Object> get props => [query];
}