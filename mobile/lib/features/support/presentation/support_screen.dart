import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_buttons.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../../core/widgets/ss_inputs.dart';
import '../../../core/widgets/ss_states.dart';
import '../../../shared/models/misc_models.dart';
import '../../profile/data/profile_repository.dart';

final faqsProvider = FutureProvider.family<List<FaqModel>, String>((ref, query) async {
  return ref.watch(profileRepositoryProvider).getFaqs(query: query);
});

class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key, this.initialOrderRef});

  final String? initialOrderRef;

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _query = '';
  String? _expandedFaqId;

  @override
  void initState() {
    super.initState();
    if (widget.initialOrderRef != null && widget.initialOrderRef!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openContactSheet());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openContactSheet() async {
    final subjectCtrl = TextEditingController(
      text: widget.initialOrderRef != null
          ? 'Help with order #${widget.initialOrderRef}'
          : '',
    );
    final orderCtrl = TextEditingController(text: widget.initialOrderRef ?? '');
    final msgCtrl = TextEditingController();
    String category = widget.initialOrderRef != null ? 'repair' : 'general';
    final formKey = GlobalKey<FormState>();

    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.primaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Contact support', style: AppTypography.sectionTitle(size: 18)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Topic'),
                    items: const [
                      DropdownMenuItem(value: 'repair', child: Text('Clothing repair')),
                      DropdownMenuItem(value: 'rental', child: Text('Rental booking')),
                      DropdownMenuItem(value: 'booking', child: Text('Pickup & schedule')),
                      DropdownMenuItem(value: 'general', child: Text('General inquiry')),
                    ],
                    onChanged: (v) => setSheetState(() => category = v ?? 'general'),
                  ),
                  const SizedBox(height: 10),
                  SsTextField(
                    label: 'Subject',
                    controller: subjectCtrl,
                    validator: (v) => v == null || v.trim().length < 3 ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  SsTextField(
                    label: 'Order reference (optional)',
                    controller: orderCtrl,
                    hintText: 'e.g. SS-2048',
                  ),
                  const SizedBox(height: 10),
                  SsTextField(
                    label: 'Message',
                    controller: msgCtrl,
                    maxLines: 4,
                    validator: (v) =>
                        v == null || v.trim().length < 10 ? 'Enter at least 10 characters' : null,
                  ),
                  const SizedBox(height: 16),
                  SsPrimaryButton(
                    label: 'Send message',
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      await ref.read(profileRepositoryProvider).submitSupportRequest(
                            subject: subjectCtrl.text.trim(),
                            category: category,
                            orderRef: orderCtrl.text.trim(),
                            message: msgCtrl.text.trim(),
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop(true);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    subjectCtrl.dispose();
    orderCtrl.dispose();
    msgCtrl.dispose();

    if (sent == true && mounted) {
      ref.invalidate(notificationsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Support request submitted. We will reply shortly.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final faqsAsync = ref.watch(faqsProvider(_query));

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SsBackHeader(title: 'Help & support'),
              const SizedBox(height: 14),
              Text('How can we help?', style: AppTypography.editorialDisplay(size: 30)),
              const SizedBox(height: 6),
              Text(
                'Find answers or get in touch with our support team.',
                style: AppTypography.caption(size: 12.5),
              ),
              const SizedBox(height: 14),
              SsSearchField(
                controller: _searchCtrl,
                hintText: 'Search for help',
                onChanged: (val) {
                  _debounce?.cancel();
                  _debounce = Timer(const Duration(milliseconds: 250), () {
                    if (mounted) setState(() => _query = val.trim());
                  });
                },
              ),
              const SizedBox(height: 18),
              Text('Popular topics', style: AppTypography.sectionTitle(size: 16)),
              const SizedBox(height: 12),
              faqsAsync.when(
                data: (faqs) => Column(
                  children: faqs.map((faq) {
                    final expanded = _expandedFaqId == faq.id;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: InkWell(
                        onTap: () => setState(() => _expandedFaqId = expanded ? null : faq.id),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(faq.question, style: AppTypography.body(size: 13)),
                                ),
                                Icon(
                                  expanded
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.chevron_right_rounded,
                                  color: AppColors.secondaryText,
                                ),
                              ],
                            ),
                            if (expanded) ...[
                              const SizedBox(height: 8),
                              Text(faq.answer, style: AppTypography.caption(size: 12)),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                loading: () => const SsLoadingIndicator(),
                error: (e, _) => SsErrorState(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(faqsProvider(_query)),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _openContactSheet,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.softBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Still need a hand?', style: AppTypography.sectionTitle(size: 16)),
                      const SizedBox(height: 4),
                      Text('Our team is happy to help you.', style: AppTypography.caption(size: 11.5)),
                      const SizedBox(height: 10),
                      Text('Contact support →', style: AppTypography.cardTitle(size: 12.5)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
