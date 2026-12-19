import 'visit.dart';

abstract interface class VisitRepository {
  Future<void> save(Visit visit);
  Future<List<Visit>> forDay(DateTime day);
  Future<void> syncPending();
}
