import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../domain/lead.dart';
import '../domain/lead_status.dart';
import 'lead_detail_controller.dart';

class EditLeadScreen extends ConsumerStatefulWidget {
  const EditLeadScreen({super.key, required this.leadId});

  final String leadId;

  @override
  ConsumerState<EditLeadScreen> createState() => _EditLeadScreenState();
}

class _EditLeadScreenState extends ConsumerState<EditLeadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _email = TextEditingController();
  final _company = TextEditingController();
  final _source = TextEditingController();
  final _agent = TextEditingController();
  final _description = TextEditingController();

  LeadStatus _status = LeadStatus.newLead;
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    _email.dispose();
    _company.dispose();
    _source.dispose();
    _agent.dispose();
    _description.dispose();
    super.dispose();
  }

  void _populate(Lead lead) {
    if (_initialized) return;
    _name.text = lead.name;
    _mobile.text = lead.mobile;
    _email.text = lead.email;
    _company.text = lead.company;
    _source.text = lead.source;
    _agent.text = lead.assignedAgent;
    _description.text = lead.description;
    _status = lead.status;
    _initialized = true;
  }

  Future<void> _save(Lead current) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.selectionClick();
      return;
    }

    setState(() => _saving = true);
    try {
      final updated = current.copyWith(
        name: _name.text.trim(),
        mobile: _mobile.text.trim(),
        email: _email.text.trim(),
        company: _company.text.trim(),
        source: _source.text.trim(),
        status: _status,
        assignedAgent: _agent.text.trim(),
        description: _description.text.trim(),
      );
      await ref
          .read(leadDetailControllerProvider(widget.leadId).notifier)
          .updateLead(updated);
      HapticFeedback.lightImpact();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lead updated successfully')),
        );
        context.pop();
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final leadAsync = ref.watch(leadDetailControllerProvider(widget.leadId));
    final statusColors = context.statusColors;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Lead')),
      body: leadAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref
              .read(leadDetailControllerProvider(widget.leadId).notifier)
              .refresh(),
        ),
        data: (lead) {
          _populate(lead);
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      controller: _name,
                      label: 'Lead Name',
                      prefixIcon: Icons.person_outline_rounded,
                      textInputAction: TextInputAction.next,
                      validator: (v) => Validators.required(v, 'Lead name'),
                      enabled: !_saving,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _mobile,
                      label: 'Mobile Number',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: Validators.phone,
                      enabled: !_saving,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _email,
                      label: 'Email Address',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: Validators.email,
                      enabled: !_saving,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _company,
                      label: 'Company Name',
                      prefixIcon: Icons.business_outlined,
                      textInputAction: TextInputAction.next,
                      validator: (v) => Validators.required(v, 'Company name'),
                      enabled: !_saving,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _source,
                      label: 'Lead Source',
                      prefixIcon: Icons.hub_outlined,
                      textInputAction: TextInputAction.next,
                      validator: (v) => Validators.required(v, 'Lead source'),
                      enabled: !_saving,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<LeadStatus>(
                      initialValue: _status,
                      decoration: const InputDecoration(
                        labelText: 'Lead Status',
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      items: LeadStatus.values
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color:
                                          statusColors.forStatus(s).foreground,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Text(s.label),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _saving
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _status = value);
                              }
                            },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _agent,
                      label: 'Assigned Agent',
                      prefixIcon: Icons.support_agent_outlined,
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          Validators.required(v, 'Assigned agent'),
                      enabled: !_saving,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _description,
                      label: 'Description',
                      prefixIcon: Icons.notes_rounded,
                      maxLines: 4,
                      enabled: !_saving,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: 'Save Changes',
                      icon: Icons.check_rounded,
                      isLoading: _saving,
                      onPressed: () => _save(lead),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
