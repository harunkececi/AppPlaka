enum PlateType {
  original,
  app,
}

class PlateAnalysis {
  final String plateText;
  final PlateType result;
  final double confidence; // 0 - 1 arası
  final List<String> details;
  final DateTime createdAt;

  const PlateAnalysis({
    required this.plateText,
    required this.result,
    required this.confidence,
    required this.details,
    required this.createdAt,
  });

  String get resultLabel =>
      result == PlateType.original ? 'ORİJİNAL PLAKA' : 'APP PLAKA';

  String get confidencePercent => '${(confidence * 100).round()}%';
}

