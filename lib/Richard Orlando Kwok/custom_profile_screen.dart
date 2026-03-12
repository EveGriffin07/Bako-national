import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class CustomProfileScreen extends StatefulWidget {
  const CustomProfileScreen({super.key});

  @override
  State<CustomProfileScreen> createState() => _CustomProfileScreenState();
}

class _CustomProfileScreenState extends State<CustomProfileScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  File? _image;
  String? _imageUrl;
  DateTime? _birthday;
  String? _displayName;
  String? _role;
  bool _isLoading = false;
  bool _isSaving = false;
  final _firestore = FirebaseFirestore.instance;

  final List<String> _avatarAssets = [
    'assets/images/bear.png',
    'assets/images/chameleon.png',
    'assets/images/crocodile.png',
    'assets/images/hen.png',
    'assets/images/shark.png',
    'assets/images/sloth.png',
  ];

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    if (user == null) return;
    setState(() => _isLoading = true);

    try {
      final docRef = _firestore.collection('users').doc(user!.uid);
      final doc = await docRef.get();

      if (!doc.exists) {
        await docRef.set({
          'displayName': user!.email?.split('@').first ?? 'New User',
          'photoUrl': null,
          'birthday': null,
          'createdAt': FieldValue.serverTimestamp(),
          'role': 'customer',
          'active': true,
        });
      } else {
        if (doc.data()?['active'] == false) {
          await docRef.update({
            'active': true,
            'reactivatedAt': FieldValue.serverTimestamp(),
          });
        }
      }

      final updatedDoc = await docRef.get();
      final data = updatedDoc.data()!;

      setState(() {
        _imageUrl = data['photoUrl'];
        _displayName = data['displayName'];
        _birthday = data['birthday'] != null
            ? DateTime.tryParse(data['birthday'])
            : null;
        _role = data['role'];
      });
    } catch (e) {
      _showMessage('Failed to load profile', isError: true);
      debugPrint('Profile load error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> handleSignIn(UserCredential userCredential) async {
    final user = userCredential.user;
    if (user == null) return;

    final userDoc = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final doc = await userDoc.get();

    if (doc.exists && (doc.data()?['active'] == false)) {
      await userDoc.update({
        'active': true,
        'reactivatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> _pickImage() async {
    if (user == null || _isSaving) return;

    final selected = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Choose Avatar'),
          content: SizedBox(
            width: double.maxFinite,
            child: GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              children: _avatarAssets.map((asset) {
                return GestureDetector(
                  onTap: () => Navigator.pop(context, asset),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CircleAvatar(
                      backgroundImage: AssetImage(asset),
                      radius: 30,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );

    if (selected == null) return;

    setState(() => _isSaving = true);

    try {
      await _firestore.collection('users').doc(user!.uid).update({
        'photoUrl': selected,
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      setState(() {
        _imageUrl = selected;
        _image = null;
      });

      _showMessage('Avatar updated successfully!');
    } catch (e) {
      _showMessage('Failed to update avatar', isError: true);
      debugPrint('Avatar update error: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _pickBirthday() async {
    if (_isSaving) return;

    final picked = await showDatePicker(
      context: context,
      initialDate: _birthday ?? DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked == null) return;

    setState(() => _isSaving = true);
    try {
      await _firestore.collection('users').doc(user!.uid).update({
        'birthday': picked.toIso8601String(),
        'lastUpdated': FieldValue.serverTimestamp(),
      });
      setState(() => _birthday = picked);
      _showMessage('Birthday updated successfully!');
    } catch (e) {
      _showMessage('Failed to update birthday', isError: true);
      debugPrint('Birthday update error: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _updateDisplayName() async {
    if (_isSaving) return;

    final nameController = TextEditingController(text: _displayName ?? '');

    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Display Name'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Enter your name',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, nameController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newName == null || newName.isEmpty) return;

    setState(() => _isSaving = true);
    try {
      await _firestore.collection('users').doc(user!.uid).update({
        'displayName': newName,
        'lastUpdated': FieldValue.serverTimestamp(),
      });

      setState(() => _displayName = newName);
      _showMessage('Name updated successfully!');
    } catch (e) {
      _showMessage('Failed to update name', isError: true);
      debugPrint('Name update error: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _confirmDeactivateAccount() async {
    if (_role == 'admin') {
      _showMessage('Admin accounts cannot be deactivated', isError: true);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Deactivation'),
        content: const Text(
          'Are you sure you want to deactivate your account?\n\n'
              'You can reactivate later by signing in again.\n\n'
              'All your data will be preserved but you won\'t be able to access the app until you reactivate.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Deactivate', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _deactivateAccount();
    }
  }

  Future<void> _deactivateAccount() async {
    if (user == null || _isSaving) return;

    setState(() => _isSaving = true);
    try {
      await _firestore.collection('users').doc(user!.uid).update({
        'active': false,
        'deactivatedAt': FieldValue.serverTimestamp(),
      });

      await FirebaseAuth.instance.signOut();
      if (mounted) {
        _showMessage('Account deactivated successfully');
      }
    } catch (e) {
      if (mounted) {
        _showMessage('Failed to deactivate account', isError: true);
      }
      debugPrint('Deactivation error: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _changeEmail() async {
    if (_isSaving || user == null) return;

    final emailController = TextEditingController(text: user!.email ?? '');

    final newEmail = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Email'),
        content: TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'New Email',
            hintText: 'Enter new email',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, emailController.text.trim()),
            child: const Text('Send Verification'),
          ),
        ],
      ),
    );

    if (newEmail == null || newEmail.isEmpty || newEmail == user!.email) return;

    setState(() => _isSaving = true);
    try {
      await user!.verifyBeforeUpdateEmail(newEmail);
      _showMessage('Verification link sent to $newEmail. Please confirm from your inbox to update your email.');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        _showMessage('Please reauthenticate to change your email.', isError: true);
      } else {
        _showMessage('Failed to send verification email: ${e.message}', isError: true);
      }
    } catch (e) {
      _showMessage('Unexpected error occurred.', isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _refreshEmailStatus() async {
    if (user == null) return;

    setState(() => _isSaving = true);
    try {
      await user!.reload();
      final refreshedUser = FirebaseAuth.instance.currentUser;
      if (mounted) {
        setState(() {});
        _showMessage('Email refreshed: ${refreshedUser!.email}');
      }
    } catch (e) {
      _showMessage('Failed to refresh email status', isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildProfileItem(IconData icon, String title, String? value, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.green.shade800),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(value ?? 'Not set', style: TextStyle(color: Colors.grey.shade600)),
      trailing: _isSaving
          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.edit, color: Colors.grey),
      onTap: _isSaving ? null : onTap,
    );
  }

  Widget _buildProfileImage() {
    const double avatarSize = 100;

    Widget avatar;
    if (_image != null) {
      avatar = Image.file(_image!, fit: BoxFit.cover);
    } else if (_imageUrl != null) {
      avatar = _imageUrl!.startsWith('assets/')
          ? Image.asset(_imageUrl!, fit: BoxFit.cover)
          : Image.network(
        _imageUrl!,
        fit: BoxFit.cover,
        cacheWidth: avatarSize.round(),
        loadingBuilder: (context, child, progress) =>
        progress == null ? child : const CircularProgressIndicator(),
        errorBuilder: (context, error, stackTrace) =>
            Icon(Icons.person, size: avatarSize * 0.7),
      );
    } else {
      avatar = Icon(Icons.person, size: avatarSize * 0.7);
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: avatarSize,
          height: avatarSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.green.shade800, width: 2),
          ),
          child: ClipOval(child: _isSaving ? const Center(child: CircularProgressIndicator()) : avatar),
        ),
        if (!_isSaving)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.green.shade800,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(6),
              child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(backgroundColor: Colors.green.shade800, elevation: 0),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        backgroundColor: Colors.green.shade800,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _isSaving ? null : _pickImage,
              child: _buildProfileImage(),
            ),
            const SizedBox(height: 16),
            Text(_displayName ?? 'No name set', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(user?.email ?? 'No email', style: TextStyle(color: Colors.grey.shade600)),
            if (_role == 'admin')
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Chip(
                  label: const Text('ADMIN'),
                  backgroundColor: Colors.blue[100],
                  labelStyle: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                ),
              ),
            const SizedBox(height: 24),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  _buildProfileItem(Icons.person, 'Display Name', _displayName, _updateDisplayName),
                  const Divider(height: 1, indent: 16),
                  _buildProfileItem(Icons.cake, 'Birthday', _birthday != null ? DateFormat('MMMM d, y').format(_birthday!) : null, _pickBirthday),
                  const Divider(height: 1, indent: 16),
                  _buildProfileItem(Icons.email, 'Email', user?.email, _changeEmail),
                ],
              ),
            ),
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: _isSaving ? null : _refreshEmailStatus,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh Email Status'),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Sign Out'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _isSaving ? null : () async {
                  await FirebaseAuth.instance.signOut();
                },
              ),
            ),
            if (_role != 'admin') ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: _isSaving ? null : _confirmDeactivateAccount,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.red.shade300),
                    ),
                  ),
                  child: const Text('Deactivate Account'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
