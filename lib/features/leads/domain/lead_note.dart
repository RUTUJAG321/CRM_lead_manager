import 'package:equatable/equatable.dart';

class LeadNote extends Equatable {
  const LeadNote({
    required this.id,
    required this.leadId,
    required this.authorName,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final String leadId;
  final String authorName;
  final String content;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, leadId, authorName, content, createdAt];
}
