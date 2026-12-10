import 'package:equatable/equatable.dart';
import 'lead_note.dart';
import 'lead_status.dart';

class Lead extends Equatable {
  const Lead({
    required this.id,
    required this.name,
    required this.mobile,
    required this.email,
    required this.company,
    required this.source,
    required this.status,
    required this.assignedAgent,
    required this.description,
    required this.createdAt,
    this.notes = const [],
  });

  final String id;
  final String name;
  final String mobile;
  final String email;
  final String company;
  final String source;
  final LeadStatus status;
  final String assignedAgent;
  final String description;
  final DateTime createdAt;
  final List<LeadNote> notes;

  Lead copyWith({
    String? id,
    String? name,
    String? mobile,
    String? email,
    String? company,
    String? source,
    LeadStatus? status,
    String? assignedAgent,
    String? description,
    DateTime? createdAt,
    List<LeadNote>? notes,
  }) {
    return Lead(
      id: id ?? this.id,
      name: name ?? this.name,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      company: company ?? this.company,
      source: source ?? this.source,
      status: status ?? this.status,
      assignedAgent: assignedAgent ?? this.assignedAgent,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        mobile,
        email,
        company,
        source,
        status,
        assignedAgent,
        description,
        createdAt,
        notes,
      ];
}
