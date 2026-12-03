import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../core/leader_constants.dart';
import '../ajudan/ajudan_dashboard_view.dart';
import '../admin/bagian_umum_dashboard_view.dart';
import '../pimpinan/pimpinan_dashboard_view.dart';
import 'register_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool isLoading = false;

  void _login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username dan password wajib diisi!')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final email = '$username@protokoltoba.com';
      
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user?.uid)
          .get();

      if (!mounted) return;
      setState(() {
        isLoading = false;
      });

      if (userDoc.exists) {
        final userData = userDoc.data()!;
        final role = userData['role']?.toString().trim() ?? 'Ajudan';
        final roleLower = role.toLowerCase();
        
        final name = userData['name']?.toString() ?? 'Pengguna OPD';
        final usr = userData['username']?.toString() ?? username;
        final uid = userCredential.user!.uid;

        Widget destinationView;

        // Pengecekan apakah user adalah pimpinan berdasarkan role atau nama yang cocok dengan LeaderConstants
        bool isLeaderRole = roleLower == 'pimpinan' || LeaderConstants.list.any((leader) => leader.toUpperCase() == name.toUpperCase());

        if (roleLower == 'bagian umum' || roleLower == 'admin') {
          destinationView = const BagianUmumDashboardView();
        } else if (isLeaderRole) {
          destinationView = PimpinanDashboardView(
            leaderName: name,
          );
        } else {
          destinationView = AjudanDashboardView(
            currentRole: role,
            leaderName: name,
            userName: name,
            username: usr,
            userId: uid,
          );
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => destinationView),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data profil pengguna tidak ditemukan di database!')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login gagal: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/logo_toba.png',
                      height: 70,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.admin_panel_settings_rounded, size: 60, color: AppConstants.primaryColor);
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'PROKIMPA TOBA',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppConstants.primaryColor),
                    textAlign: TextAlign.center,
                  ),
                  const Text(
                    'Sistem Gestun Agenda Pimpinan',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: isLoading ? null : _login,
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text('Masuk (Login)', style: TextStyle(fontSize: 16)),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RegisterView()),
                      );
                    },
                    child: const Text('Belum punya akun? Daftar di sini'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}