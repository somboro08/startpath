import 'package:equatable/equatable.dart';

class WeeklyReview extends Equatable {
  const WeeklyReview({
    required this.id,
    required this.weekStart,
    required this.done,
    required this.notDone,
    required this.blocked,
    required this.decisions,
    required this.summary,
  });

  final String id;
  final DateTime weekStart;
  final List<String> done;
  final List<String> notDone;
  final List<String> blocked;
  final List<String> decisions;
  final String summary;

  @override
  List<Object?> get props =>
      [id, weekStart, done, notDone, blocked, decisions, summary];
}

class Decision extends Equatable {
  const Decision({
    required this.id,
    required this.text,
    required this.madeAt,
    this.reviewId,
  });

  final String id;
  final String text;
  final DateTime madeAt;
  final String? reviewId;

  @override
  List<Object?> get props => [id, text, madeAt, reviewId];
}
