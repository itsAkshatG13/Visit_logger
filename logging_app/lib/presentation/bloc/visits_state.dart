import '../../domain/visit.dart';

enum SaveStatus { idle, saving, saved, failed }

class VisitsState {
  const VisitsState({
    this.visits,
    this.error = false,
    this.refreshing = false,
    this.saveStatus = SaveStatus.idle,
  });
  final List<Visit>? visits;
  final bool error, refreshing;
  final SaveStatus saveStatus;
  VisitsState copyWith({
    List<Visit>? visits,
    bool? error,
    bool? refreshing,
    SaveStatus? saveStatus,
  }) => VisitsState(
    visits: visits ?? this.visits,
    error: error ?? this.error,
    refreshing: refreshing ?? this.refreshing,
    saveStatus: saveStatus ?? this.saveStatus,
  );
}
