import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/error/app_exception.dart';
import '../../dashboard/data/dashboard_model.dart';
import '../domain/lead_status.dart';
import '../domain/paged_leads.dart';
import 'lead_model.dart';
import 'note_model.dart';

final mockLeadDataSourceProvider = Provider<MockLeadDataSource>(
  (ref) => MockLeadDataSource(),
);

class MockLeadDataSource {
  MockLeadDataSource({
    this.latency = const Duration(milliseconds: 350),
    this.simulateError = false,
  }) : _leads = _seedLeads();

  final Duration latency;
  bool simulateError;
  final List<LeadModel> _leads;
  final List<Activity> _activities = _seedActivities();

  List<LeadModel> get allLeadsSnapshot => List.unmodifiable(_leads);

  Future<PagedLeads> fetchLeads({
    String query = '',
    LeadStatus? status,
    int page = 1,
    int pageSize = 10,
  }) async {
    await Future<void>.delayed(latency);
    if (simulateError) {
      throw const ServerException('Unable to fetch leads from server.');
    }

    final filtered = filterLeads(
      _leads,
      query: query,
      status: status,
    );

    final start = (page - 1) * pageSize;
    if (start >= filtered.length) {
      return PagedLeads(
        items: const [],
        page: page,
        pageSize: pageSize,
        totalCount: filtered.length,
        hasMore: false,
      );
    }

    final end = (start + pageSize).clamp(0, filtered.length);
    return PagedLeads(
      items: filtered.sublist(start, end),
      page: page,
      pageSize: pageSize,
      totalCount: filtered.length,
      hasMore: end < filtered.length,
    );
  }

  static List<LeadModel> filterLeads(
    List<LeadModel> source, {
    String query = '',
    LeadStatus? status,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    final digitsQuery = query.replaceAll(RegExp(r'[^0-9+]'), '');

    return source.where((lead) {
      if (status != null && lead.status != status) {
        return false;
      }
      if (normalizedQuery.isEmpty) return true;

      final nameMatch = lead.name.toLowerCase().contains(normalizedQuery);
      final normalizedMobile = lead.mobile.replaceAll(RegExp(r'[^0-9+]'), '');
      final mobileMatch = lead.mobile.toLowerCase().contains(normalizedQuery) ||
          (digitsQuery.isNotEmpty && normalizedMobile.contains(digitsQuery));

      return nameMatch || mobileMatch;
    }).toList();
  }

  Future<LeadModel> fetchLeadById(String id) async {
    await Future<void>.delayed(latency);
    if (simulateError) {
      throw const ServerException('Unable to load lead details.');
    }
    final index = _leads.indexWhere((l) => l.id == id);
    if (index == -1) {
      throw const NotFoundException('Lead not found.');
    }
    return _leads[index];
  }

  Future<LeadModel> updateLead(LeadModel updated) async {
    await Future<void>.delayed(latency);
    if (simulateError) {
      throw const ServerException('Failed to save lead changes.');
    }
    final index = _leads.indexWhere((l) => l.id == updated.id);
    if (index == -1) {
      throw const NotFoundException('Lead not found.');
    }
    _leads[index] = updated;
    _activities.insert(
      0,
      Activity(
        title: 'Updated ${updated.name}',
        subtitle: '${updated.company} · ${updated.status.label}',
        time: DateTime.now(),
        type: ActivityType.status,
      ),
    );
    return updated;
  }

  Future<LeadModel> updateLeadStatus(String id, LeadStatus status) async {
    await Future<void>.delayed(latency);
    if (simulateError) {
      throw const ServerException('Failed to update lead status.');
    }
    final index = _leads.indexWhere((l) => l.id == id);
    if (index == -1) {
      throw const NotFoundException('Lead not found.');
    }
    final current = _leads[index];
    final updated = LeadModel.fromEntity(current.copyWith(status: status));
    _leads[index] = updated;
    _activities.insert(
      0,
      Activity(
        title: '${updated.name} marked ${status.label}',
        subtitle: 'Status changed from ${current.status.label}',
        time: DateTime.now(),
        type: ActivityType.status,
      ),
    );
    return updated;
  }

  Future<NoteModel> addNote(
    String leadId, {
    required String content,
    required String authorName,
  }) async {
    await Future<void>.delayed(latency);
    if (simulateError) {
      throw const ServerException('Failed to add follow-up note.');
    }
    final index = _leads.indexWhere((l) => l.id == leadId);
    if (index == -1) {
      throw const NotFoundException('Lead not found.');
    }
    final note = NoteModel(
      id: 'n_${DateTime.now().microsecondsSinceEpoch}',
      leadId: leadId,
      authorName: authorName,
      content: content.trim(),
      createdAt: DateTime.now(),
    );
    final current = _leads[index];
    _leads[index] = LeadModel.fromEntity(
      current.copyWith(notes: [note, ...current.notes]),
    );
    _activities.insert(
      0,
      Activity(
        title: 'Note added for ${current.name}',
        subtitle: note.content,
        time: note.createdAt,
        type: ActivityType.note,
      ),
    );
    return note;
  }

  DashboardStats computeStats() {
    var newCount = 0;
    var interestedCount = 0;
    var convertedCount = 0;

    for (final lead in _leads) {
      switch (lead.status) {
        case LeadStatus.newLead:
          newCount++;
        case LeadStatus.interested:
          interestedCount++;
        case LeadStatus.converted:
          convertedCount++;
        case LeadStatus.contacted:
        case LeadStatus.lost:
          break;
      }
    }

    return DashboardStats(
      total: _leads.length,
      newLeads: newCount,
      interested: interestedCount,
      converted: convertedCount,
    );
  }

  List<Activity> recentActivities({int limit = 8}) =>
      _activities.take(limit).toList();

  static List<Activity> _seedActivities() {
    final now = DateTime.now();
    return [
      Activity(
        title: 'Called Amit Sharma',
        subtitle: 'Discussed annual enterprise seat pricing',
        time: now.subtract(const Duration(minutes: 14)),
        type: ActivityType.call,
      ),
      Activity(
        title: 'Email sent to Priya Nair',
        subtitle: 'Shared SOC-2 compliance & security brief',
        time: now.subtract(const Duration(hours: 1)),
        type: ActivityType.email,
      ),
      Activity(
        title: 'Rahul Verma marked Converted',
        subtitle: 'Signed 24-month CRM enterprise agreement',
        time: now.subtract(const Duration(hours: 3)),
        type: ActivityType.status,
      ),
      Activity(
        title: 'Note added for Sneha Patil',
        subtitle: 'Schedule technical walkthrough on Friday at 11 AM',
        time: now.subtract(const Duration(hours: 6)),
        type: ActivityType.note,
      ),
      Activity(
        title: 'Called Karan Mehta',
        subtitle: 'Left voicemail, follow-up scheduled tomorrow',
        time: now.subtract(const Duration(days: 1)),
        type: ActivityType.call,
      ),
    ];
  }

  static List<LeadModel> _seedLeads() {
    final now = DateTime.now();
    return [
      LeadModel(
        id: 'L-101',
        name: 'Amit Sharma',
        mobile: '+919820112233',
        email: 'amit.sharma@novatech.in',
        company: 'NovaTech Systems',
        source: 'Website',
        status: LeadStatus.interested,
        assignedAgent: 'Rutuja Patil',
        description:
            'Evaluating multi-region CRM rollout for 120 inside sales reps.',
        createdAt: now.subtract(const Duration(hours: 4)),
        notes: [
          NoteModel(
            id: 'n1',
            leadId: 'L-101',
            authorName: 'Rutuja Patil',
            content: 'Requested custom API integration quote by Wednesday.',
            createdAt: now.subtract(const Duration(hours: 2)),
          ),
          NoteModel(
            id: 'n2',
            leadId: 'L-101',
            authorName: 'Rutuja Patil',
            content: 'Initial discovery call completed; strong sponsor.',
            createdAt: now.subtract(const Duration(days: 1)),
          ),
        ],
      ),
      LeadModel(
        id: 'L-102',
        name: 'Priya Nair',
        mobile: '+919845098765',
        email: 'priya.nair@finbridge.co',
        company: 'FinBridge Capital',
        source: 'LinkedIn',
        status: LeadStatus.contacted,
        assignedAgent: 'Rutuja Patil',
        description:
            'Interested in automated lead scoring and compliance audit trail.',
        createdAt: now.subtract(const Duration(hours: 9)),
        notes: [
          NoteModel(
            id: 'n3',
            leadId: 'L-102',
            authorName: 'Rutuja Patil',
            content: 'Sent product deck and security questionnaire.',
            createdAt: now.subtract(const Duration(hours: 5)),
          ),
        ],
      ),
      LeadModel(
        id: 'L-103',
        name: 'Rahul Verma',
        mobile: '+919811223344',
        email: 'rahul.verma@cloudscale.io',
        company: 'CloudScale Solutions',
        source: 'Referral',
        status: LeadStatus.converted,
        assignedAgent: 'Vikram Joshi',
        description:
            'Signed 45-user Enterprise plan with SSO and custom reporting.',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      LeadModel(
        id: 'L-104',
        name: 'Sneha Patil',
        mobile: '+919765432109',
        email: 'sneha@meridianhealth.org',
        company: 'Meridian Health',
        source: 'Inbound Call',
        status: LeadStatus.newLead,
        assignedAgent: 'Rutuja Patil',
        description:
            'Looking for clinic partnership pipeline tracking across 8 cities.',
        createdAt: now.subtract(const Duration(days: 1, hours: 6)),
      ),
      LeadModel(
        id: 'L-105',
        name: 'Karan Mehta',
        mobile: '+919900112244',
        email: 'karan.mehta@apexlogistics.com',
        company: 'Apex Logistics',
        source: 'Trade Show',
        status: LeadStatus.contacted,
        assignedAgent: 'Ananya Rao',
        description:
            'Met at SaaS Summit; needs mobile-first field sales CRM.',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      LeadModel(
        id: 'L-106',
        name: 'Divya Krishnan',
        mobile: '+919886554433',
        email: 'divya@kinetixlabs.ai',
        company: 'Kinetix Labs',
        source: 'Website',
        status: LeadStatus.interested,
        assignedAgent: 'Rutuja Patil',
        description:
            'AI SaaS startup scaling outbound BDR team from 10 to 35.',
        createdAt: now.subtract(const Duration(days: 2, hours: 8)),
      ),
      LeadModel(
        id: 'L-107',
        name: 'Arjun Malhotra',
        mobile: '+919810998877',
        email: 'arjun@zenithretail.in',
        company: 'Zenith Retail',
        source: 'Partner',
        status: LeadStatus.lost,
        assignedAgent: 'Vikram Joshi',
        description:
            'Deferred CRM migration until Q3 fiscal budget approval.',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      LeadModel(
        id: 'L-108',
        name: 'Meera Deshmukh',
        mobile: '+919822334455',
        email: 'meera@auroraedtech.com',
        company: 'Aurora EdTech',
        source: 'LinkedIn',
        status: LeadStatus.newLead,
        assignedAgent: 'Ananya Rao',
        description:
            'Admissions counselors need WhatsApp and call-logging integration.',
        createdAt: now.subtract(const Duration(days: 3, hours: 5)),
      ),
      LeadModel(
        id: 'L-109',
        name: 'Siddharth Kapoor',
        mobile: '+919871234567',
        email: 'siddharth@veloceauto.in',
        company: 'Veloce Mobility',
        source: 'Website',
        status: LeadStatus.converted,
        assignedAgent: 'Rutuja Patil',
        description: 'Dealership B2B fleet team onboarded cleanly.',
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      LeadModel(
        id: 'L-110',
        name: 'Neha Kulkarni',
        mobile: '+919823456789',
        email: 'neha@prismdesigns.co',
        company: 'Prism Studio',
        source: 'Referral',
        status: LeadStatus.interested,
        assignedAgent: 'Ananya Rao',
        description: 'Agency account managers evaluating deal stage tracking.',
        createdAt: now.subtract(const Duration(days: 4, hours: 7)),
      ),
      LeadModel(
        id: 'L-111',
        name: 'Rohan Iyer',
        mobile: '+919840112299',
        email: 'rohan.iyer@veritascloud.com',
        company: 'Veritas Cloud',
        source: 'Inbound Call',
        status: LeadStatus.newLead,
        assignedAgent: 'Vikram Joshi',
        description: 'Inbound enterprise inquiry for 80+ regional reps.',
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      LeadModel(
        id: 'L-112',
        name: 'Pooja Bansal',
        mobile: '+919818765432',
        email: 'pooja@orbitpayments.in',
        company: 'Orbit Payments',
        source: 'Trade Show',
        status: LeadStatus.contacted,
        assignedAgent: 'Rutuja Patil',
        description: 'Merchant acquisition lead tracking across tier-2 cities.',
        createdAt: now.subtract(const Duration(days: 5, hours: 9)),
      ),
      LeadModel(
        id: 'L-113',
        name: 'Aditya Menon',
        mobile: '+919895123456',
        email: 'aditya@solarisenergy.in',
        company: 'Solaris Renewables',
        source: 'Website',
        status: LeadStatus.interested,
        assignedAgent: 'Vikram Joshi',
        description: 'Commercial rooftop solar B2B pipeline modernization.',
        createdAt: now.subtract(const Duration(days: 6)),
      ),
      LeadModel(
        id: 'L-114',
        name: 'Tanvi Saxena',
        mobile: '+919829876543',
        email: 'tanvi@elevatehr.io',
        company: 'Elevate People Ops',
        source: 'LinkedIn',
        status: LeadStatus.converted,
        assignedAgent: 'Ananya Rao',
        description: 'Closed annual Pro workspace for 25 account executives.',
        createdAt: now.subtract(const Duration(days: 7)),
      ),
      LeadModel(
        id: 'L-115',
        name: 'Nikhil Choudhary',
        mobile: '+919826543210',
        email: 'nikhil@atlasbuild.in',
        company: 'Atlas Infra',
        source: 'Partner',
        status: LeadStatus.lost,
        assignedAgent: 'Vikram Joshi',
        description: 'Selected legacy on-prem ERP module instead.',
        createdAt: now.subtract(const Duration(days: 8)),
      ),
      LeadModel(
        id: 'L-116',
        name: 'Shreya Chatterjee',
        mobile: '+919830112233',
        email: 'shreya@harborbio.com',
        company: 'Harbor Biotech',
        source: 'Website',
        status: LeadStatus.newLead,
        assignedAgent: 'Rutuja Patil',
        description: 'Diagnostic lab distributor network follow-up system.',
        createdAt: now.subtract(const Duration(days: 9)),
      ),
      LeadModel(
        id: 'L-117',
        name: 'Manish Tiwari',
        mobile: '+919893445566',
        email: 'manish@crestsupply.com',
        company: 'Crest Supply Chain',
        source: 'Inbound Call',
        status: LeadStatus.contacted,
        assignedAgent: 'Ananya Rao',
        description: 'Demo booked for regional warehouse sales directors.',
        createdAt: now.subtract(const Duration(days: 10)),
      ),
      LeadModel(
        id: 'L-118',
        name: 'Anjali Gokhale',
        mobile: '+919821334477',
        email: 'anjali@bluepeak.vc',
        company: 'BluePeak Ventures',
        source: 'Referral',
        status: LeadStatus.converted,
        assignedAgent: 'Rutuja Patil',
        description: 'Portfolio founder deal-flow & investor CRM workspace.',
        createdAt: now.subtract(const Duration(days: 11)),
      ),
      LeadModel(
        id: 'L-119',
        name: 'Varun Reddy',
        mobile: '+919849001122',
        email: 'varun@stratosmedia.in',
        company: 'Stratos Media',
        source: 'LinkedIn',
        status: LeadStatus.interested,
        assignedAgent: 'Vikram Joshi',
        description: 'Ad sales team migrating from spreadsheets.',
        createdAt: now.subtract(const Duration(days: 12)),
      ),
      LeadModel(
        id: 'L-120',
        name: 'Kavita Hegde',
        mobile: '+919844778899',
        email: 'kavita@greenleafagro.com',
        company: 'GreenLeaf AgriTech',
        source: 'Trade Show',
        status: LeadStatus.newLead,
        assignedAgent: 'Ananya Rao',
        description: 'Distributor onboarding pipeline for South India.',
        createdAt: now.subtract(const Duration(days: 13)),
      ),
      LeadModel(
        id: 'L-121',
        name: 'Deepak Khanna',
        mobile: '+919814556677',
        email: 'deepak@ironcladsec.io',
        company: 'Ironclad Security',
        source: 'Website',
        status: LeadStatus.interested,
        assignedAgent: 'Rutuja Patil',
        description: 'MSSP sales team looking for SLA reminder workflows.',
        createdAt: now.subtract(const Duration(days: 14)),
      ),
      LeadModel(
        id: 'L-122',
        name: 'Swati Sengupta',
        mobile: '+919831990011',
        email: 'swati@lumenanalytics.ai',
        company: 'Lumen Analytics',
        source: 'Partner',
        status: LeadStatus.contacted,
        assignedAgent: 'Vikram Joshi',
        description: 'Follow-up after partner referral intro call.',
        createdAt: now.subtract(const Duration(days: 15)),
      ),
      LeadModel(
        id: 'L-123',
        name: 'Gaurav Bhatia',
        mobile: '+919873221100',
        email: 'gaurav@beaconfreight.com',
        company: 'Beacon Freight',
        source: 'Inbound Call',
        status: LeadStatus.lost,
        assignedAgent: 'Ananya Rao',
        description: 'Chose internal custom tool; revisit in 6 months.',
        createdAt: now.subtract(const Duration(days: 16)),
      ),
      LeadModel(
        id: 'L-124',
        name: 'Ishita Bose',
        mobile: '+919836554422',
        email: 'ishita@pixelcraft.co',
        company: 'PixelCraft Commerce',
        source: 'Website',
        status: LeadStatus.converted,
        assignedAgent: 'Rutuja Patil',
        description: 'D2C enterprise agency upgraded to annual contract.',
        createdAt: now.subtract(const Duration(days: 17)),
      ),
      LeadModel(
        id: 'L-125',
        name: 'Harshvardhan Rao',
        mobile: '+919848667788',
        email: 'harsh@quantumrobotics.in',
        company: 'Quantum Robotics',
        source: 'LinkedIn',
        status: LeadStatus.newLead,
        assignedAgent: 'Vikram Joshi',
        description: 'Industrial automation B2B sales pipeline inquiry.',
        createdAt: now.subtract(const Duration(days: 18)),
      ),
    ];
  }
}
