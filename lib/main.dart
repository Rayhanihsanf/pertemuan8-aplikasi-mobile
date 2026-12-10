import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:latihan_firebase/auth_wrap.dart';
import 'package:latihan_firebase/firebase_options.dart';
import 'package:latihan_firebase/notification_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Inisialisasi Firebase
  // Inisialisasi menggunakan opsi yang di-generate sesuai platform
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Daftarkan handler untuk pesan saat aplikasi background / mati   // BARU
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  //   await Firebase.initializeApp();
  runApp(const MyApp());
  // Inisialisasi notifikasi (izin, token, listener)                  // BARU
  await NotificationService.init();
}
class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

@override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Firebase Auth Simple',
      navigatorKey: navigatorKey,
      // DIUBAH: pakai Material 3 dengan warna dasar biru agar tampilan lebih modern
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      // Menggunakan StreamBuilder untuk mendeteksi status login
      home: const AuthWrapper(),
    );
  }
}
