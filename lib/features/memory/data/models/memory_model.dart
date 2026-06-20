class MemoryModel {
  final String id;

  final String memoryType;

  final String memoryValue;

  final int importanceScore;

  final String source;

  MemoryModel({
    required this.id,
    required this.memoryType,
    required this.memoryValue,
    required this.importanceScore,
    required this.source,
  });

  factory MemoryModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return MemoryModel(
      id: json['id'],
      memoryType: json['memory_type'],
      memoryValue: json['memory_value'],
      importanceScore:
          json['importance_score'],
      source: json['source'],
    );
  }
}