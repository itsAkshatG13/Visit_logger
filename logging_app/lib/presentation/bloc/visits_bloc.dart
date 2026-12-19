import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/visit_repository.dart';
import 'visits_event.dart';
import 'visits_state.dart';

class VisitsBloc extends Bloc<VisitsEvent, VisitsState> {
  VisitsBloc(this.repository) : super(const VisitsState()) {
    on<VisitSubmitted>(_save);
    on<VisitsRefreshRequested>(_refresh);
    _timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => add(const VisitsRefreshRequested()),
    );
    add(const VisitsRefreshRequested());
  }
  final VisitRepository repository;
  late final Timer _timer;
  bool _refreshAgain = false;

  Future<void> _save(VisitSubmitted event, Emitter<VisitsState> emit) async {
    if (state.saveStatus == SaveStatus.saving) return;
    emit(state.copyWith(saveStatus: SaveStatus.saving));
    try {
      await repository.save(event.visit);
    } catch (_) {
      emit(state.copyWith(saveStatus: SaveStatus.failed));
      return;
    }
    emit(state.copyWith(saveStatus: SaveStatus.saved));
    if (!isClosed) add(const VisitsRefreshRequested());
  }

  Future<void> _refresh(
    VisitsRefreshRequested event,
    Emitter<VisitsState> emit,
  ) async {
    // Coalesce overlapping triggers while allowing offline saves during uploads.
    if (state.refreshing) {
      _refreshAgain = true;
      return;
    }
    emit(state.copyWith(refreshing: true));
    try {
      do {
        _refreshAgain = false;
        final local = await repository.forDay(DateTime.now());
        if (emit.isDone) return;
        emit(state.copyWith(visits: local, error: false));
        await repository.syncPending();
        final updated = await repository.forDay(DateTime.now());
        if (emit.isDone) return;
        emit(state.copyWith(visits: updated));
      } while (_refreshAgain);
      emit(state.copyWith(refreshing: false));
    } catch (_) {
      emit(state.copyWith(error: true, refreshing: false));
    }
  }

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}
