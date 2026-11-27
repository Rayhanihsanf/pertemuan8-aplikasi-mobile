import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:latihan_firebase/fcm_token_card.dart';
import 'package:latihan_firebase/kelas_notification_card.dart'; // BARU

// DIUBAH: seluruh tampilan dashboard dirapikan jadi kartu-kartu berurutan:
// profil -> info akun -> Notifikasi FCM -> Notifikasi Kelas (paling bawah).
class UserInfoScreen extends StatelessWidget {
  final User user;

  const UserInfoScreen({Key? key, required this.user}) : super(key: key);

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
  }

  /// BARU: format tanggal sederhana (dd/MM/yyyy HH:mm).
  String _formatDate(DateTime? t) {
    if (t == null) return '-';
    String two(int n) => n.toString().padLeft(2, '0');
    final l = t.toLocal();
    return '${two(l.day)}/${two(l.month)}/${l.year} ${two(l.hour)}:${two(l.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard User'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        // Dibatasi lebarnya supaya tetap rapi di layar lebar / web
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ---------- 1. Profil ----------
                Card.outlined(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.colorScheme.primary,
                              width: 3,
                            ),
                          ),
                          child: const CircleAvatar(
                            radius: 56, // DIUBAH: 90 -> 56 (sebelumnya terlalu besar)
                            backgroundColor: Colors.grey,
                            backgroundImage: NetworkImage(
                              'https://i.ibb.co.com/ccMq2yRN/barista2.jpg',
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Rayhan Ihsan Fadhilah',
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '1126180062 | Teknik Informatika',
                          style: theme.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        const Chip(
                          avatar: Icon(Icons.check_circle,
                              size: 18, color: Colors.green),
                          label: Text('Login Berhasil'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ---------- 2. Info akun ----------
                Card.outlined(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.badge_outlined),
                        title: const Text('UID'),
                        subtitle: SelectableText(user.uid),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: const Text('Email'),
                        subtitle: Text(user.email ?? 'Tidak ada email'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          user.emailVerified
                              ? Icons.verified_outlined
                              : Icons.warning_amber_outlined,
                          color: user.emailVerified
                              ? Colors.green
                              : Colors.orange,
                        ),
                        title: const Text('Email Terverifikasi'),
                        subtitle: Text(user.emailVerified ? 'Ya' : 'Tidak'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.access_time),
                        title: const Text('Terakhir Login'),
                        subtitle:
                            Text(_formatDate(user.metadata.lastSignInTime)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ---------- 3. Notifikasi FCM (token) ----------
                const FcmTokenCard(),
                const SizedBox(height: 16),

                // ---------- 4. Notifikasi Kelas (PALING BAWAH) ----------
                const KelasNotificationSection(), // BARU
              ],
            ),
          ),
        ),
      ),
    );
  }
}
