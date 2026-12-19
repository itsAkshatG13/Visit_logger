import 'dart:typed_data';

class Visit {
  const Visit({
    required this.shop,
    required this.outcome,
    required this.note,
    required this.time,
    this.photo,
    this.synced = false,
  });
  final String shop, outcome, note;
  final DateTime time;
  final Uint8List? photo;
  final bool synced;
}
