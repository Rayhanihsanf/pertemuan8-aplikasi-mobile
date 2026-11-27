import 'package:flutter/material.dart';
import 'package:latihan_firebase/notification_detail_screen.dart';
import 'package:latihan_firebase/notification_service.dart';

/// BARU (file baru): bagian "Notifikasi Kelas".
/// Ditaruh paling bawah di dashboard. Menampilkan status langganan topic
/// "kelas" dan riwayat notifikasi yang masuk. Klik item -> halaman detail.
class KelasNotificationSection extends StatelessWidget {
  const KelasNotificationSection({super.key});

  String _formatTime(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t.day)}/${two(t.month)} ${two(t.hour)}:${two(t.minute)}';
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
            // ---------- Header + status topic ----------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(Icons.school_outlined, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('Notifikasi Kelas',
                        style: theme.textTheme.titleMedium),
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: NotificationService.kelasSubscribed,
                    builder: (context, subscribed, _) => Chip(
                      visualDensity: VisualDensity.compact,
                      avatar: Icon(
                        subscribed ? Icons.check_circle : Icons.error_outline,
                        size: 18,
                        color: subscribed ? Colors.green : Colors.orange,
                      ),
                      label: Text(
                        subscribed ? 'Topic: kelas' : 'Belum terhubung',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // ---------- Daftar notifikasi ----------
            ValueListenableBuilder<List<NotificationItem>>(
              valueListenable: NotificationService.history,
              builder: (context, items, _) {
                if (items.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(Icons.inbox_outlined,
                            size: 48, color: theme.colorScheme.outline),
                        const SizedBox(height: 8),
                        Text(
                          'Belum ada notifikasi masuk.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    for (final item in items)
                      ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.notifications),
                        ),
                        title: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          item.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Text(
                          _formatTime(item.receivedAt),
                          style: theme.textTheme.bodySmall,
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                NotificationDetailScreen(data: item.data),
                          ),
                        ),
                      ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: TextButton.icon(
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Hapus riwayat'),
                          onPressed: () =>
                              NotificationService.history.value = [],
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
