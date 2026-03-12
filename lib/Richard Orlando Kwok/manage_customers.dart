import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class ManageCustomers extends StatefulWidget {
  @override
  _ManageCustomersState createState() => _ManageCustomersState();
}

class _ManageCustomersState extends State<ManageCustomers> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isAdmin = false;
  String? _errorMessage;
  bool _showActiveOnly = true; // Toggle for filter

  @override
  void initState() {
    super.initState();
    _checkAdminStatus();
  }

  Future<void> _checkAdminStatus() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        setState(() {
          _isAdmin = doc.data()?['role'] == 'admin';
        });
      }
    } catch (e) {
      setState(() => _errorMessage = 'Error verifying admin status: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error checking admin status: $e')),
      );
    }
  }

  Widget _buildStatusIndicator(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? Colors.green[100] : Colors.grey[300],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isActive ? Icons.check_circle : Icons.remove_circle,
            color: isActive ? Colors.green : Colors.grey,
            size: 16,
          ),
          const SizedBox(width: 4),
          Text(
            isActive ? 'Active' : 'Inactive',
            style: TextStyle(
              color: isActive ? Colors.green[800] : Colors.grey[800],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: const Center(
          child: Text('You must be an admin to access this page'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Accounts'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_showActiveOnly ? Icons.toggle_on : Icons.toggle_off),
            onPressed: () {
              setState(() {
                _showActiveOnly = !_showActiveOnly;
              });
            },
            tooltip: _showActiveOnly ? 'Show all accounts' : 'Show active only',
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _showActiveOnly
            ? _firestore
            .collection('users')
            .where('role', isEqualTo: 'customer')
            .where('active', isEqualTo: true)
            .orderBy('createdAt', descending: true)
            .snapshots()
            : _firestore
            .collection('users')
            .where('role', isEqualTo: 'customer')
            .orderBy('active', descending: true)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  const Text('Error loading customers'),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(() {}),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data!.docs;

          if (users.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.people_outline, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    _showActiveOnly
                        ? 'No active customer accounts'
                        : 'No customer accounts found',
                    style: const TextStyle(fontSize: 18),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index].data() as Map<String, dynamic>;
              final userId = users[index].id;
              final createdAt = user['createdAt'] as Timestamp?;
              final displayName = user['displayName'] ?? '';
              final email = user['email'] ?? '';
              final isActive = user['active'] ?? true;
              final deactivatedAt = user['deactivatedAt'] as Timestamp?;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: Text(
                    displayName.isNotEmpty ? displayName : 'No Name',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isActive ? null : Colors.grey,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(email),
                      if (createdAt != null)
                        Text(
                          'Joined: ${DateFormat('MMM d, y').format(createdAt.toDate())}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      if (!isActive && deactivatedAt != null)
                        Text(
                          'Deactivated: ${DateFormat('MMM d, y').format(deactivatedAt.toDate())}',
                          style: const TextStyle(fontSize: 12, color: Colors.red),
                        ),
                    ],
                  ),
                  trailing: _buildStatusIndicator(isActive),
                ),
              );
            },
          );
        },
      ),
    );
  }
}