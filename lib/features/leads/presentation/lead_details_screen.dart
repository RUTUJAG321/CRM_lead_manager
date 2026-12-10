import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/router/route_names.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/lead.dart';
import 'lead_detail_controller.dart';
import 'widgets/lead_action_bar.dart';
import 'widgets/notes_section.dart';
import 'widgets/status_bottom_sheet.dart';

class LeadDetailsScreen extends ConsumerStatefulWidget {
  const LeadDetailsScreen({super.key, required this.leadId});

  final String leadId;

  @override
  ConsumerState<LeadDetailsScreen> createState() => _LeadDetailsScreenState();
}

class _LeadDetailsScreenState extends ConsumerState<LeadDetailsScreen> {
  bool _updatingStatus = false;

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'L';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? scheme.error : null,
      ),
    );
  }

  Future<void> _launchCall(String mobile) async {
    final uri = Uri(scheme: 'tel', path: mobile.trim());
    HapticFeedback.selectionClick();
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        _showSnackBar('No phone dialer available on this device.', isError: true);
      }
    } catch (_) {
      _showSnackBar('Unable to open phone dialer.', isError: true);
    }
  }

  Future<void> _launchEmail(Lead lead) async {
    final uri = Uri(
      scheme: 'mailto',
      path: lead.email.trim(),
      queryParameters: {
        'subject': 'Follow up regarding ${lead.company}',
      },
    );
    HapticFeedback.selectionClick();
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        _showSnackBar('No email client available on this device.', isError: true);
      }
    } catch (_) {
      _showSnackBar('Unable to open email client.', isError: true);
    }
  }

  Future<void> _changeStatus(Lead lead) async {
    final nextStatus = await showStatusBottomSheet(
      context,
      currentStatus: lead.status,
    );
    if (nextStatus == null || nextStatus == lead.status) return;

    setState(() => _updatingStatus = true);
    try {
      await ref
          .read(leadDetailControllerProvider(widget.leadId).notifier)
          .updateStatus(nextStatus);
      HapticFeedback.lightImpact();
      _showSnackBar('Status updated to ${nextStatus.label}');
    } on AppException catch (e) {
      _showSnackBar(e.message, isError: true);
    } catch (_) {
      _showSnackBar('Could not update lead status.', isError: true);
    } finally {
      if (mounted) setState(() => _updatingStatus = false);
    }
  }

  Future<void> _addNote(String content) async {
    final userName = ref.read(
      authControllerProvider.select((s) => s.valueOrNull?.user?.name ?? 'Agent'),
    );
    try {
      await ref
          .read(leadDetailControllerProvider(widget.leadId).notifier)
          .addNote(content: content, authorName: userName);
      HapticFeedback.lightImpact();
      _showSnackBar('Follow-up note added');
    } on AppException catch (e) {
      _showSnackBar(e.message, isError: true);
      rethrow;
    } catch (_) {
      _showSnackBar('Failed to add follow-up note.', isError: true);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final leadAsync = ref.watch(leadDetailControllerProvider(widget.leadId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lead Details'),
        actions: [
          if (leadAsync.hasValue)
            IconButton(
              tooltip: 'Edit Lead',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  context.push(Routes.editLeadPath(widget.leadId)),
            ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: leadAsync.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                message: error.toString(),
                onRetry: () => ref
                    .read(leadDetailControllerProvider(widget.leadId).notifier)
                    .refresh(),
              ),
              data: (lead) => RefreshIndicator(
                onRefresh: () => ref
                    .read(leadDetailControllerProvider(widget.leadId).notifier)
                    .refresh(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: scheme.primaryContainer,
                              child: Text(
                                _initials(lead.name),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: scheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    lead.name,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    lead.company,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Wrap(
                                    spacing: AppSpacing.sm,
                                    runSpacing: AppSpacing.xs,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      StatusChip(status: lead.status),
                                      Text(
                                        'Added ${DateFormatter.date(lead.createdAt)}',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm + 4),
                    LeadActionBar(
                      isUpdatingStatus: _updatingStatus,
                      onCall: () => _launchCall(lead.mobile),
                      onEmail: () => _launchEmail(lead),
                      onUpdateStatus: () => _changeStatus(lead),
                      onEdit: () =>
                          context.push(Routes.editLeadPath(widget.leadId)),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Lead Information',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm + 4),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          children: [
                            _DetailRow(
                              icon: Icons.person_outline_rounded,
                              label: 'Full Name',
                              value: lead.name,
                            ),
                            const Divider(height: AppSpacing.lg),
                            _DetailRow(
                              icon: Icons.phone_outlined,
                              label: 'Mobile Number',
                              value: lead.mobile,
                            ),
                            const Divider(height: AppSpacing.lg),
                            _DetailRow(
                              icon: Icons.email_outlined,
                              label: 'Email Address',
                              value: lead.email,
                            ),
                            const Divider(height: AppSpacing.lg),
                            _DetailRow(
                              icon: Icons.business_outlined,
                              label: 'Company Name',
                              value: lead.company,
                            ),
                            const Divider(height: AppSpacing.lg),
                            _DetailRow(
                              icon: Icons.hub_outlined,
                              label: 'Lead Source',
                              value: lead.source,
                            ),
                            const Divider(height: AppSpacing.lg),
                            _DetailRow(
                              icon: Icons.flag_outlined,
                              label: 'Status',
                              valueWidget: StatusChip(status: lead.status),
                            ),
                            const Divider(height: AppSpacing.lg),
                            _DetailRow(
                              icon: Icons.support_agent_outlined,
                              label: 'Assigned Agent',
                              value: lead.assignedAgent,
                            ),
                            const Divider(height: AppSpacing.lg),
                            _DetailRow(
                              icon: Icons.notes_rounded,
                              label: 'Description',
                              value: lead.description.isEmpty
                                  ? 'No description provided'
                                  : lead.description,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    NotesSection(
                      notes: lead.notes,
                      onAddNote: _addNote,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    this.value,
    this.valueWidget,
  });

  final IconData icon;
  final String label;
  final String? value;
  final Widget? valueWidget;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: scheme.secondary),
        const SizedBox(width: AppSpacing.sm + 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              if (valueWidget != null)
                valueWidget!
              else
                Text(
                  value ?? '',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
