import 'package:flutter/material.dart';
import 'core/auth/auth_gate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ngzipdusdgziahfwyglq.supabase.co',
    anonKey: 'sb_publishable_51JmdIfPHcrrCIylHll-Rw_eMRsjUM6',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthGate(), // ⬅️ PENTING
    );
  }
}

