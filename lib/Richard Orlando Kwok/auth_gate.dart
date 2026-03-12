import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../Chik Bowei/main.dart';
import 'admin_dashboard.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Future<Widget> _redirectBasedOnRole(User user) async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

    if (doc.exists) {
      final role = doc.data()?['role'];
      if (role == 'admin') {
        return const AdminDashboard();
      }
    }

    return MainScreen();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          // Not logged in → show login/register UI
          return Theme(
            data: Theme.of(context).copyWith(
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            child: SignInScreen(
              providers: [EmailAuthProvider()],
              showAuthActionSwitch: true,
              actions: [
                AuthStateChangeAction<SignedIn>((context, state) async {
                  final user = FirebaseAuth.instance.currentUser;
                  if (user != null) {
                    final userDoc = FirebaseFirestore.instance.collection('users').doc(user.uid);

                    // Only assign 'user' role if new
                    final doc = await userDoc.get();
                    if (!doc.exists) {
                      await userDoc.set({
                        'uid': user.uid,
                        'email': user.email,
                        'role': 'customer',
                        'displayName': user.email?.split('@').first ?? 'New User',
                        'createdAt': FieldValue.serverTimestamp(),
                        'photoUrl': null,
                      });
                    }
                  }
                }),
              ],
              headerBuilder: (context, constraints, shrinkOffset) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Image.asset(
                    'assets/images/8653081.png',
                    height: 160,
                    fit: BoxFit.contain,
                  ),
                );
              },
              subtitleBuilder: (context, action) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    action == AuthAction.signIn
                        ? 'Welcome to Bako National Park! Please sign in to continue.'
                        : 'Join Bako National Park and help protect our nature!',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                );
              },
              footerBuilder: (context, action) {
                return const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Text(
                    'By signing in, you agree to our terms of service.',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              },
            ),
          );
        }

        // Logged in → redirect based on Firestore role
        return FutureBuilder<Widget>(
          future: _redirectBasedOnRole(snapshot.data!),
          builder: (context, roleSnapshot) {
            if (!roleSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return roleSnapshot.data!;
          },
        );
      },
    );
  }
}
