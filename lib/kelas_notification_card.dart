import 'package:flutter/material.dart';
import 'package:latihan_firebase/api/api_service.dart';
import 'package:latihan_firebase/models/app_notification.dart';
import 'package:latihan_firebase/notification_detail_screen.dart';

/// Bagian "Notifikasi Kelas" pada dashboard.
///
/// Data diambil dari endpoint backend yang sama dengan Kotak Masuk agar
/// daftar notifikasi dan status bacanya tetap konsisten.
class KelasNotificationSection extends StatefulWidget {
  const KelasNotificationSection({super.key});

  @override
  State<KelasNotificationSection> createState() =>
      _KelasNotificationSectionState();
}

class _KelasNotificationSectionState
    extends State<KelasNotificationSection> {
  late Future<NotificationPage> _notificationsFuture;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _loadNotifications() {
    _notificationsFuture = ApiService.getNotifications();
  }

  Future<void> _refresh() async {
    final future = ApiService.getNotifications();

    setState(() {
      _notificationsFuture = future;
    });

    await future;
  }

  Future<void> _openNotification(
    AppNotification notification,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NotificationDetailScreen(
          data: notification.toDetailMap(),
        ),
      ),
    );

    if (mounted) {
      await _refresh();
    }
  }

  String _formatTime(DateTime dateTime) {
    final localTime = dateTime.toLocal();

    String twoDigits(int value) =>
        value.toString().padLeft(2, '0');

    return '${twoDigits(localTime.day)}/${twoDigits(localTime.month)}/${localTime.year} '
        '${twoDigits(localTime.hour)}:${twoDigits(localTime.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(
                    Icons.school_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Notifikasi Kelas',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const Chip(
                    visualDensity: VisualDensity.compact,
                    avatar: Icon(
                      Icons.cloud_done_outlined,
                      size: 18,
                    ),
                    label: Text('Sinkron server'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            FutureBuilder<NotificationPage>(
              future: _notificationsFuture,
              builder: (context, snapshot) {
                // Loading
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                // Error
                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.cloud_off_outlined,
                          size: 40,
                          color: Colors.grey,
                        ),

                        const SizedBox(height: 8),

                        Text(
                          snapshot.error.toString(),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),

                        const SizedBox(height: 8),

                        TextButton.icon(
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  );
                }

                final items = snapshot.data?.items ?? [];

                // Empty notification
                if (items.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 48,
                          color: theme.colorScheme.outline,
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Belum ada notifikasi masuk.',
                          style: theme.textTheme.bodyMedium,
                        ),

                        const SizedBox(height: 8),

                        TextButton.icon(
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Muat ulang'),
                        ),
                      ],
                    ),
                  );
                }

                // Notification list
                return Column(
                  children: [
                    for (final item in items)
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: item.isRead
                              ? theme.colorScheme
                                  .surfaceContainerHighest
                              : theme.colorScheme.primaryContainer,
                          child: Icon(
                            item.isRead
                                ? Icons.drafts_outlined
                                : Icons.mark_email_unread_outlined,
                            color: item.isRead
                                ? theme.colorScheme.onSurfaceVariant
                                : theme.colorScheme
                                    .onPrimaryContainer,
                          ),
                        ),

                        title: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: item.isRead
                                ? FontWeight.normal
                                : FontWeight.bold,
                          ),
                        ),

                        subtitle: Text(
                          item.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        trailing: Text(
                          _formatTime(item.createdAt),
                          style: theme.textTheme.bodySmall,
                          textAlign: TextAlign.end,
                        ),

                        onTap: () => _openNotification(item),
                      ),

                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: TextButton.icon(
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Perbarui'),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}