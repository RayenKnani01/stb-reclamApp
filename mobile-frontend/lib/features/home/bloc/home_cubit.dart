import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/socket_service.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../claims/repositories/claims_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final AuthRepository _authRepo;
  final ClaimsRepository _claimsRepo;
  final SocketService _socket;

  HomeCubit(this._authRepo, this._claimsRepo, this._socket) : super(const HomeLoading()) {
    _socket.on('claim:created', _onCreated);
    _socket.on('claim:updated', _onUpdated);
    _socket.on('claim:deleted', _onDeleted);
  }

  Future<void> load() async {
    emit(const HomeLoading());
    try {
      final results = await Future.wait([
        _authRepo.getCurrentUser(),
        _claimsRepo.getClaimsStats(),
        _claimsRepo.getClaims(limit: 5, sortBy: 'createdAt', sortOrder: 'desc'),
      ]);
      final claimsResponse = results[2];
      emit(HomeLoaded(
        user: results[0],
        stats: results[1],
        recentClaims: claimsResponse['items'] as List<dynamic>,
      ));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  // New claims are always created with status SOUMISE (the "pending" bucket) —
  // see backend ClaimsService.create() — so total/pending can be bumped without
  // re-fetching stats.
  void _onCreated(dynamic payload) {
    final current = state;
    if (current is! HomeLoaded) return;
    final claim = Map<String, dynamic>.from(payload as Map);
    if (current.recentClaims.any((c) => c['_id'] == claim['_id'])) return;

    final recentClaims = [claim, ...current.recentClaims];
    if (recentClaims.length > 5) recentClaims.removeLast();

    final stats = <String, dynamic>{...current.stats};
    stats['total'] = ((stats['total'] as int?) ?? 0) + 1;
    stats['pending'] = ((stats['pending'] as int?) ?? 0) + 1;

    emit(HomeLoaded(user: current.user, stats: stats, recentClaims: recentClaims));
  }

  void _onUpdated(dynamic payload) {
    final current = state;
    if (current is! HomeLoaded) return;
    final claim = Map<String, dynamic>.from(payload as Map);
    final recentClaims =
        current.recentClaims.map((c) => c['_id'] == claim['_id'] ? claim : c).toList();
    emit(HomeLoaded(user: current.user, stats: current.stats, recentClaims: recentClaims));
  }

  // Deletion is only allowed for pending claims (backend enforces this), so
  // total/pending can be decremented unconditionally — this event only ever
  // fires for the current user's own claim (see RealtimeService.emitToUser).
  void _onDeleted(dynamic payload) {
    final current = state;
    if (current is! HomeLoaded) return;
    final id = (payload as Map)['id'];
    final recentClaims = current.recentClaims.where((c) => c['_id'] != id).toList();

    final stats = <String, dynamic>{...current.stats};
    final total = (stats['total'] as int?) ?? 0;
    final pending = (stats['pending'] as int?) ?? 0;
    stats['total'] = total > 0 ? total - 1 : 0;
    stats['pending'] = pending > 0 ? pending - 1 : 0;

    emit(HomeLoaded(user: current.user, stats: stats, recentClaims: recentClaims));
  }

  @override
  Future<void> close() {
    _socket.off('claim:created', _onCreated);
    _socket.off('claim:updated', _onUpdated);
    _socket.off('claim:deleted', _onDeleted);
    return super.close();
  }
}
