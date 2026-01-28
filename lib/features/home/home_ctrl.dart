import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/quote.dart';
import '../../data/repositories/quote_repo.dart';
import '../../data/repositories/task_repo.dart';

final quoteProv = FutureProvider.autoDispose<Quote>((ref) async {
  final repo = ref.read(quoteRepoProv);
  return repo.getRandom();
});

final statsProv = FutureProvider.autoDispose<HomeStats>((ref) async {
  final repo = ref.read(taskRepoProv);
  final total = await repo.count();
  final done = await repo.count(isDone: true);
  final pending = await repo.count(isDone: false);
  return HomeStats(total: total, done: done, pending: pending);
});

class HomeStats {
  final int total;
  final int done;
  final int pending;

  HomeStats({
    required this.total,
    required this.done,
    required this.pending,
  });
}
