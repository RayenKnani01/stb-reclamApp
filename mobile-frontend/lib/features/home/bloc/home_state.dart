import 'package:equatable/equatable.dart';

abstract class HomeState extends Equatable {
  const HomeState();
  @override
  List<Object?> get props => [];
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  final Map<String, dynamic> user;
  final Map<String, dynamic> stats;
  final List<dynamic> recentClaims;

  const HomeLoaded({required this.user, required this.stats, required this.recentClaims});

  @override
  List<Object?> get props => [user, stats, recentClaims];
}

class HomeError extends HomeState {
  final String message;
  const HomeError(this.message);
  @override
  List<Object?> get props => [message];
}
