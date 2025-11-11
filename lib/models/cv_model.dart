class CVModel {
  final String id;
  final String userId;
  final String cvText;
  final String fileName;
  final DateTime createdAt;

  CVModel({
    required this.id,
    required this.userId,
    required this.cvText,
    required this.fileName,
    required this.createdAt,
  });

  factory CVModel.fromJson(Map<String, dynamic> json) {
    return CVModel(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      cvText: json['cv_text'] as String,
      fileName: json['file_name'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'cv_text': cvText,
      'file_name': fileName,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
