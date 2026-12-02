import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/socket_service.dart';
import '../repositories/claims_repository.dart';
import 'claims_list_state.dart';

class ClaimsListCubit extends Cubit<ClaimsListState> {
  final ClaimsRepository _repo;
  final SocketService _socket;

  ClaimsListCubit(this._repo, this._socket) : super(const ClaimsListInitial()) {
    _socket.on('claim:created', _onCreated);
    _socket.on('claim:updated', _onUpdated);
    _socket.on('claim:deleted', _onDeleted);
  }

  void _onCreated(dynamic payload) {
    final current = state;
    if (current is! ClaimsListLoaded) return;
    final claim = Map<String, dynamic>.from(payload as Map);
    if (current.claims.any((c) => c['_id'] == claim['_id'])) return;
    emit(current.copyWith(claims: [claim, ...current.claims]));
  }

  void _onUpdated(dynamic payload) {
    final current = state;
    if (current is! ClaimsListLoaded) return;
    final claim = Map<String, dynamic>.from(payload as Map);
    emit(current.copyWith(
      claims: current.claims.map((c) => c['_id'] == claim['_id'] ? claim : c).toList(),
    ));
  }

  void _onDeleted(dynamic payload) {
    final current = state;
    if (current is! ClaimsListLoaded) return;
    final id = (payload as Map)['id'];
    emit(current.copyWith(claims: current.claims.where((c) => c['_id'] != id).toList()));
  }

  @override
  Future<void> close() {
    _socket.off('claim:created', _onCreated);
    _socket.off('claim:updated', _onUpdated);
    _socket.off('claim:deleted', _onDeleted);
    return super.close();
  }

  Future<void> load({String? status, String search = ''}) async {
    emit(const ClaimsListLoading());
    try {
      final response = await _repo.getClaims(
        page: 1,
        status: status,
        search: search.isNotEmpty ? search : null,
      );
      final meta = response['meta'] as Map<String, dynamic>? ?? {};
      emit(ClaimsListLoaded(
        claims: response['items'] as List<dynamic>,
        statusFilter: status,
        search: search,
        page: 1,
        totalPages: meta['totalPages'] ?? 1,
      ));
    } catch (e) {
      emit(ClaimsListError(e.toString()));
    }
  }

  Future<void> refresh() async {
    final current = state;
    if (current is ClaimsListLoaded) {
      await load(status: current.statusFilter, search: current.search);
    } else {
      await load();
    }
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! ClaimsListLoaded || current.loadingMore || !current.hasMore) return;

    emit(current.copyWith(loadingMore: true));
    try {
      final response = await _repo.getClaims(
        page: current.page + 1,
        status: current.statusFilter,
        search: current.search.isNotEmpty ? current.search : null,
      );
      final newItems = response['items'] as List<dynamic>;
      emit(current.copyWith(
        claims: [...current.claims, ...newItems],
        page: current.page + 1,
        loadingMore: false,
      ));
    } catch (_) {
      emit(current.copyWith(loadingMore: false));
    }
  }

  void setFilter(String? status) => load(status: status, search: _currentSearch);
  void setSearch(String search) => load(status: _currentStatus, search: search);

  String get _currentSearch => state is ClaimsListLoaded ? (state as ClaimsListLoaded).search : '';
  String? get _currentStatus => state is ClaimsListLoaded ? (state as ClaimsListLoaded).statusFilter : null;
}
