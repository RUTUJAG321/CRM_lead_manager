import '../domain/lead_note.dart';

class NoteModel extends LeadNote {
  const NoteModel({
    required super.id,
    required super.leadId,
    required super.authorName,
    required super.content,
    required super.createdAt,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as String,
      leadId: json['leadId'] as String,
      authorName: json['authorName'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  factory NoteModel.fromEntity(LeadNote note) {
    return NoteModel(
      id: note.id,
      leadId: note.leadId,
      authorName: note.authorName,
      content: note.content,
      createdAt: note.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'leadId': leadId,
      'authorName': authorName,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
