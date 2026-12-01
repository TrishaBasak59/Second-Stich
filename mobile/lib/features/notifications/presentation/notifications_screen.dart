import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../../core/widgets/ss_states.dart';
import '../../../shared/models/misc_models.dart';
import '../../profile/data/profile_repository.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconFor(String type) {
    switch (type) {
      case 'repair_booking':
      case 'repair_status':
        return Icons.content_cut_rounded;
      case 'pickup_scheduled':
        return Icons.local_shipping_outlined;
      case 'rental_booking':
      case 'rental_return':
        return Icons.checkroom_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SsBackHeader(title: 'Notifications'),
              const SizedBox(height: 12),
              Expanded(
                child: notificationsAsync.when(
                  data: (res) {
                    if (res.items.isEmpty) {
                      return const SsEmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: 'All caught up',
                        subtitle: 'Updates on your repair milestones and rental bookings will appear here.',
                      );
                    }

                    final now = DateTime.now();
                    final today = <NotificationModel>[];
                    final earlier = <NotificationModel>[];

                    for (final item in res.items) {
                      final isToday = item.createdAt.year == now.year &&
                          item.createdAt.month == now.month &&
                          item.createdAt.day == now.day;
                      if (isToday) {
                        today.add(item);
                      } else {
                        earlier.add(item);
                      }
                    }

                    return RefreshIndicator(
                      color: AppColors.primaryText,
                      onRefresh: () async => ref.invalidate(notificationsProvider),
                      child: ListView(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(today.isNotEmpty ? 'Today' : 'Recent',
                                  style: AppTypography.sectionTitle(size: 16)),
                              if (res.unreadCount > 0)
                                GestureDetector(
                                  onTap: () async {
                                    await ref
                                        .read(profileRepositoryProvider)
                                        .markAllNotificationsRead();
                                    ref.invalidate(notificationsProvider);
                                  },
                                  child: Text(
                                    'Mark all as read',
                                    style: AppTypography.caption(size: 11),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ...today.map((n) => _NotificationRow(
                                item: n,
                                icon: _iconFor(n.type),
                                onTap: () async {
                                  if (!n.isRead) {
                                    await ref
                                        .read(profileRepositoryProvider)
                                        .markNotificationRead(n.id);
                                    ref.invalidate(notificationsProvider);
                                  }
                                },
                              )),
                          if (earlier.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text('Earlier', style: AppTypography.sectionTitle(size: 16)),
                            const SizedBox(height: 12),
                            ...earlier.map((n) => _NotificationRow(
                                  item: n,
                                  icon: _iconFor(n.type),
                                  onTap: () async {
                                    if (!n.isRead) {
                                      await ref
                                          .read(profileRepositoryProvider)
                                          .markNotificationRead(n.id);
                                      ref.invalidate(notificationsProvider);
                                    }
                                  },
                                )),
                          ],
                        ],
                      ),
                    );
                  },
                  loading: () => const SsLoadingIndicator(),
                  error: (err, _) => SsErrorState(
                    message: err.toString(),
                    onRetry: () => ref.invalidate(notificationsProvider),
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

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.item,
    required this.icon,
    required this.onTap,
  });

  final NotificationModel item;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: item.isRead ? AppColors.softBackground : AppColors.secondaryBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 19, color: AppColors.primaryText),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(item.title, style: AppTypography.cardTitle(size: 13.5)),
                      ),
                      if (!item.isRead)
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryText,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(item.body, style: AppTypography.caption(size: 11.5)),
                  const SizedBox(height: 3),
                  Text(
                    DateFormat('hh:mm a · MMM d').format(item.createdAt.toLocal()),
                    style: AppTypography.caption(size: 9.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
