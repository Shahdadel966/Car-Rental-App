import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/Login/Login.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/profile_cubit.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.name, required this.phone});

  final String name;
  final String phone;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final Color purple = const Color(0xFF5420A8);
  final user = FirebaseAuth.instance.currentUser!;
  late String name = widget.name;
  late String phone = widget.phone;
  bool get hasPassword =>
      user.providerData.any((info) => info.providerId == 'password');

  Future<List<String>?> askInputs(
    String title,
    List<String> labels, {
    List<String>? initial,
    List<bool>? hidden,
    String? message,
    String button = 'Save',
  }) async {
    final controllers = [
      for (int i = 0; i < labels.length; i++)
        TextEditingController(text: initial != null ? initial[i] : ''),
    ];

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message != null) Text(message),
            for (int i = 0; i < labels.length; i++)
              TextField(
                controller: controllers[i],
                obscureText: hidden != null && hidden[i],
                decoration: InputDecoration(labelText: labels[i]),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(button),
          ),
        ],
      ),
    );

    if (ok != true) return null;
    return [
      for (int i = 0; i < controllers.length; i++)
        (hidden != null && hidden[i])
            ? controllers[i].text
            : controllers[i].text.trim(),
    ];
  }
  Future<void> showResult(bool success, String message) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          success ? Icons.check_circle : Icons.error,
          color: success ? Colors.green : Colors.red,
          size: 48,
        ),
        title: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: purple),
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
  String errorText(FirebaseAuthException e) {
    switch (e.code) {
      case 'wrong-password':
      case 'invalid-credential':
        return 'Current password is wrong';
      case 'email-already-in-use':
        return 'This email is already used';
      case 'invalid-email':
        return 'Email is not valid';
      case 'weak-password':
        return 'New password is too weak';
      case 'requires-recent-login':
        return 'Please log out and log in again, then try';
      default:
        return e.message ?? 'Something went wrong';
    }
  }
  Future<void> run(Future<void> Function() action, String successMessage) async {
    try {
      await action();
      if (!mounted) return;
      await showResult(true, successMessage);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      await showResult(false, errorText(e));
    } catch (e) {
      if (!mounted) return;
      await showResult(false, 'Something went wrong');
    }
  }
  Future<void> confirmPassword(String password) async {
    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
  }
  Future<void> saveToFirestore(Map<String, dynamic> data) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(data, SetOptions(merge: true));

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      print('User UID: ${user.uid}');
      print('Saved Data: ${doc.data()}');
    } catch (e) {
      print('Firestore Error: $e');
      rethrow;
    }
  }
  Future<void> changeName() async {
    final values = await askInputs(
      'Change Name',
      ['Full Name'],
      initial: [name],
    );

    if (values == null) return;

    if (values[0].isEmpty) {
      await showResult(false, 'Name cannot be empty');
      return;
    }

    await run(() async {
      await context.read<ProfileCubit>().updateProfile(
        values[0],
        phone,
      );

      setState(() {
        name = values[0];
      });
    }, 'Profile Updated Successfully');
  }

  Future<void> changePhone() async {
    final values = await askInputs(
      'Change Phone Number',
      ['Phone Number'],
      initial: [phone],
    );

    if (values == null) return;

    final isValid = RegExp(r'^\+?[0-9]{8,15}$').hasMatch(values[0]);

    if (!isValid) {
      await showResult(false, 'Phone number is not valid');
      return;
    }

    await run(() async {
      await context.read<ProfileCubit>().updateProfile(
        name,
        values[0],
      );

      setState(() {
        phone = values[0];
      });
    }, 'Profile Updated Successfully');
  }

  Future<void> changeEmail() async {
    final values = await askInputs(
      'Change Email',
      ['New Email', 'Current Password'],
      hidden: [false, true],
    );
    if (values == null) return;

    if (values[0].isEmpty || values[1].isEmpty) {
      await showResult(false, 'Please fill all fields');
      return;
    }

    await run(() async {
      await confirmPassword(values[1]);
      await user.verifyBeforeUpdateEmail(values[0]);
    }, 'We sent a verification link to ${values[0]}. Your email will change after you open it.');
  }

  Future<void> changePassword() async {
    final values = await askInputs(
      'Change Password',
      ['Current Password', 'New Password'],
      hidden: [true, true],
    );
    if (values == null) return;

    if (values[0].isEmpty || values[1].length < 6) {
      await showResult(false, 'New password must be at least 6 characters');
      return;
    }

    await run(() async {
      await confirmPassword(values[0]);
      await user.updatePassword(values[1]);
    }, 'Password changed successfully');
  }

  Future<void> deleteAccount() async {
    final values = await askInputs(
      'Delete Account',
      hasPassword ? ['Current Password'] : [],
      hidden: hasPassword ? [true] : null,
      message: 'Your account and data will be deleted permanently.',
      button: 'Delete',
    );
    if (values == null) return;

    if (hasPassword && values[0].isEmpty) {
      await showResult(false, 'Enter your current password');
      return;
    }

    try {
      if (hasPassword) await confirmPassword(values[0]);

      final uid = user.uid;
      await user.delete();
      try {
        await FirebaseFirestore.instance.collection('users').doc(uid).delete();
      } catch (e) {}
      try {
        await GoogleSignIn.instance.signOut();
      } catch (e) {}

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const Login()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      await showResult(false, errorText(e));
    } catch (e) {
      if (!mounted) return;
      await showResult(false, 'Something went wrong');
    }
  }
  Widget settingTile(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: purple),
      title: Text(title),
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4EFFD),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4EFFD),
        elevation: 0,
        title: const Text('Edit Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Account',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            color: Colors.white,
            elevation: 0,
            child: Column(
              children: [
                settingTile(Icons.person_outline, 'Name', name, changeName),
                settingTile(Icons.phone_outlined, 'Phone Number',
                    phone.isEmpty ? 'Not added' : phone, changePhone),
                if (hasPassword) ...[
                  settingTile(Icons.email_outlined, 'Email',
                      user.email ?? '', changeEmail),
                  settingTile(Icons.lock_outline, 'Password', '********',
                      changePassword),
                ],
              ],
            ),
          ),
          if (!hasPassword)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Your account uses Google sign-in, so email and password cannot be changed here.',
              ),
            ),
          const SizedBox(height: 20),
          Card(
            color: Colors.white,
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Delete Account',
                  style: TextStyle(color: Colors.red)),
              onTap: deleteAccount,
            ),
          ),
        ],
      ),
    );
  }
}
