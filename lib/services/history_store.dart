import '../models/plate_analysis.dart';

/// Uygulama çalıştığı sürece bellek içinde analiz geçmişini tutar.
class HistoryStore {
  HistoryStore._();

  static final HistoryStore instance = HistoryStore._();

  final List<PlateAnalysis> _items = [];

  List<PlateAnalysis> get items => List.unmodifiable(_items);

  void add(PlateAnalysis analysis) {
    _items.insert(0, analysis);
  }

  void clear() {
    _items.clear();
  }
}

