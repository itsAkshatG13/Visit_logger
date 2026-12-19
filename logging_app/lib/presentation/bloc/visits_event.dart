import '../../domain/visit.dart';

sealed class VisitsEvent {
  const VisitsEvent();
}

final class VisitsRefreshRequested extends VisitsEvent {
  const VisitsRefreshRequested();
}

final class VisitSubmitted extends VisitsEvent {
  const VisitSubmitted(this.visit);
  final Visit visit;
}
