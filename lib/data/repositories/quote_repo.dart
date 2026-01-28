import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/quote.dart';
import '../sources/remote/api.dart';

final quoteRepoProv = Provider<QuoteRepo>((ref) {
  return QuoteRepo(ref.read(apiProv));
});

class QuoteRepo {
  final ApiService _api;

  QuoteRepo(this._api);

  Future<Quote> getRandom() => _api.fetchQuote();
}
