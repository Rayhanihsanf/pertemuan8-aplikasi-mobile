import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Kartu "Notifikasi FCM": menampilkan FCM Token + tombol salin.
/// Token ini yang nanti ditempel di Postman.
// DIUBAH: jadi StatefulWidget (token diambil sekali saja, tidak diulang
// setiap rebuild) dan tampilannya dirapikan dengan header + kotak token.
class FcmTokenCard extends StatefulWidget {
  const FcmTokenCard({super.key});

  @override
  State<FcmTokenCard> createState() => _FcmTokenCardState();
}

class _FcmTokenCardState extends State<FcmTokenCard> {
  late final Future<String?> _tokenFuture;

  @override
  void initState() {
    super.initState();
    // ignore: deprecated_member_use
    _tokenFuture = FirebaseMessaging.instance.getToken();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- Header ----------
            Row(
              children: [
                Icon(Icons.notifications_active_outlined,
                    color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text('Notifikasi FCM', style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Tempel token ini di Postman untuk kirim notifikasi ke perangkat ini.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),

            // ---------- Token ----------
            FutureBuilder<String?>(
              future: _tokenFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }
                final token = snapshot.data;
                final available = token != null && token.isNotEmpty;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SelectableText(
                        available ? token : 'Token tidak tersedia',
                        maxLines: 4,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontFamily: 'monospace'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      icon: const Icon(Icons.copy),
                      label: const Text('Salin Token'),
                      onPressed: available
                          ? () {
                              Clipboard.setData(ClipboardData(text: token));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Token disalin!')),
                              );
                            }
                          : null,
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
