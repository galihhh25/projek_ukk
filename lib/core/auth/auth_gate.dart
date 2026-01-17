import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:projek_ukk/features/login_page.dart';
import 'package:projek_ukk/produk/produk_page.dart';
import 'package:projek_ukk/produk/petugas_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final supabase = Supabase.instance.client;

  String? role;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    supabase.auth.onAuthStateChange.listen((data) async {
      final session = data.session;

      // 🔴 LOGOUT → RESET STATE
      if (session == null) {
        setState(() {
          role = null;
          isLoading = false;
        });
        return;
      }

      // 🟢 LOGIN → AMBIL ROLE BARU
      setState(() => isLoading = true);

      final res = await supabase
          .from('profiles')
          .select('role')
          .eq('userid', session.user.id)
          .maybeSingle();

      setState(() {
        role = res?['role']?.toString().toLowerCase();
        isLoading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // ❌ BELUM LOGIN
    if (supabase.auth.currentSession == null) {
      return const LoginPage();
    }

    // ✅ ROUTING ROLE
    if (role == 'admin') {
      return const ProdukPage();
    }

    if (role == 'petugas') {
      return const PetugasPage();
    }

    return const Scaffold(
      body: Center(child: Text('Role ora dikenal')),
    );
  }
}
