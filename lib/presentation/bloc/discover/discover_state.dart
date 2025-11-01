// lib/presentation/bloc/discover/discover_state.dart
import 'package:equatable/equatable.dart';
import 'package:flutter_application_1/data/models/user_model.dart';

abstract class DiscoverState extends Equatable {
  const DiscoverState();

  @override
  List<Object> get props => [];
}

class DiscoverInitial extends DiscoverState {}

class DiscoverLoading extends DiscoverState {}

class DiscoverLoaded extends DiscoverState {
  final List<UserModel> users;
  const DiscoverLoaded(this.users);

  @override
  List<Object> get props => [users];
}

class DiscoverError extends DiscoverState {
  final String message;
  const DiscoverError(this.message);

  @override
  List<Object> get props => [message];
}