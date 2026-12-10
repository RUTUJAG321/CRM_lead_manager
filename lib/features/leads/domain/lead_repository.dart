import 'lead.dart';
import 'lead_note.dart';
import 'lead_status.dart';
import 'paged_leads.dart';

abstract class LeadRepository {
  Future<PagedLeads> getLeads({
    String query = '',
    LeadStatus? status,
    int page = 1,
    int pageSize = 10,
  });

  Future<Lead> getLeadById(String id);

  Future<Lead> updateLead(Lead lead);

  Future<Lead> updateLeadStatus(String id, LeadStatus status);

  Future<LeadNote> addNote(
    String leadId, {
    required String content,
    required String authorName,
  });
}
