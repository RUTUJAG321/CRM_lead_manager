import '../domain/lead.dart';
import '../domain/lead_status.dart';
import 'note_model.dart';

class LeadModel extends Lead {
  const LeadModel({
    required super.id,
    required super.name,
    required super.mobile,
    required super.email,
    required super.company,
    required super.source,
    required super.status,
    required super.assignedAgent,
    required super.description,
    required super.createdAt,
    super.notes = const [],
  });

  factory LeadModel.fromJson(Map<String, dynamic> json) {
    final rawNotes = json['notes'] as List<dynamic>? ?? const [];
    return LeadModel(
      id: json['id'] as String,
      name: json['name'] as String,
      mobile: json['mobile'] as String,
      email: json['email'] as String,
      company: json['company'] as String,
      source: json['source'] as String,
      status: LeadStatus.fromApi(json['status'] as String?),
      assignedAgent: json['assignedAgent'] as String,
      description: json['description'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      notes: rawNotes
          .map((e) => NoteModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  factory LeadModel.fromEntity(Lead lead) {
    return LeadModel(
      id: lead.id,
      name: lead.name,
      mobile: lead.mobile,
      email: lead.email,
      company: lead.company,
      source: lead.source,
      status: lead.status,
      assignedAgent: lead.assignedAgent,
      description: lead.description,
      createdAt: lead.createdAt,
      notes: lead.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'mobile': mobile,
      'email': email,
      'company': company,
      'source': source,
      'status': status.apiValue,
      'assignedAgent': assignedAgent,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'notes': notes.map((n) => NoteModel.fromEntity(n).toJson()).toList(),
    };
  }
}
