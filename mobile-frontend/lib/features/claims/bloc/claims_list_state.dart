import 'package:equatable/equatable.dart';

abstract class ClaimsListState extends Equatable {
  const ClaimsListState();
  @override
  List<Object?> get props => [];
}

class ClaimsListInitial extends ClaimsListState {
  const ClaimsListInitial();
}

class ClaimsListLoading extends ClaimsListState {
  const ClaimsListLoading();
}

class ClaimsListLoaded extends ClaimsListState {
  final List<dynamic> claims;
  final String? statusFilter;
  final String search;
  final int page;
  final int totalPages;
  final bool loadingMore;

  const ClaimsListLoaded({
    required this.claims,
    required this.statusFilter,
    required this.search,
    required this.page,
    required this.totalPages,
    this.loadingMore = false,
  });

  bool get hasMore => page < totalPages;

  ClaimsListLoaded copyWith({
    List<dynamic>? claims,
    String? statusFilter,
    bool clearStatusFilter = false,
    String? search,
    int? page,
    int? totalPages,
    bool? loadingMore,
  }) {
    return ClaimsListLoaded(
      claims: claims ?? this.claims,
      statusFilter: clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      search: search ?? this.search,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      loadingMore: loadingMore ?? this.loadingMore,
    );
  }

  @override
  List<Object?> get props => [claims, statusFilter, search, page, totalPages, loadingMore];
}

class ClaimsListError extends ClaimsListState {
  final String message;
  const ClaimsListError(this.message);
  @override
  List<Object?> get props => [message];
}
