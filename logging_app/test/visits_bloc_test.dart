import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:logging_app/domain/visit.dart';
import 'package:logging_app/domain/visit_repository.dart';
import 'package:logging_app/presentation/bloc/visits_bloc.dart';
import 'package:logging_app/presentation/bloc/visits_event.dart';
import 'package:logging_app/presentation/bloc/visits_state.dart';

class DelayedRepository implements VisitRepository {
  final started = Completer<void>();
  final release = Completer<void>();
  final visits = <Visit>[];
  int attempts = 0;
  @override
  Future<List<Visit>> forDay(DateTime day) async => List.unmodifiable(visits);
  @override
  Future<void> save(Visit visit) async {
    visits.add(visit);
  }

  @override
  Future<void> syncPending() async {
    attempts++;
    if (attempts == 1) {
      started.complete();
      await release.future;
    }
  }
}

void main() {
  test('save completes during sync and schedules a follow-up pass', () async {
    final repository = DelayedRepository();
    final bloc = VisitsBloc(repository);
    addTearDown(bloc.close);
    await repository.started.future;
    final visit = Visit(
      shop: 'Corner',
      outcome: 'Closed',
      note: '',
      time: DateTime.now(),
    );
    final saved = bloc.stream.firstWhere(
      (s) => s.saveStatus == SaveStatus.saved,
    );
    bloc.add(VisitSubmitted(visit));
    expect((await saved).refreshing, isTrue);
    expect(repository.visits, [visit]);
    await Future<void>.delayed(Duration.zero);
    expect(repository.attempts, 1);
    final done = bloc.stream.firstWhere((s) => !s.refreshing);
    repository.release.complete();
    expect((await done).visits, [visit]);
    expect(repository.attempts, 2);
  });
}
