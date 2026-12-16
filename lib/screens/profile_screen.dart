
// import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/Login/Login.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_sign_in/google_sign_in.dart';
import '../cubit/profile_cubit.dart';
import 'temporary_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  final Color purple = const Color(0xFF5420A8);

  void openPage(BuildContext context, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TemporaryScreen(title: title)),
    );
  }

  // Future<void> logout(BuildContext context) async {
  //   final navigator = Navigator.of(context);

  //   await FirebaseAuth.instance.signOut();
  //   await GoogleSignIn.instance.signOut();

  //   navigator.pushAndRemoveUntil(
  //     MaterialPageRoute(builder: (context) => const Login()),
  //     (route) => false,
  //   );
  // }
  Future<void> logout(BuildContext context) async {
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const Login(),
      ),
          (route) => false,
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProfileCubit(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF4EFFD),
        appBar: AppBar(
          backgroundColor: const Color(0xFFF4EFFD),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 16),
              child: Icon(Icons.settings_outlined),
            ),
          ],
        ),

        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: const Color(0xFFDCD0F7),
                  child: Icon(Icons.person, size: 60, color: purple),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    state.name,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                Center(child: Text(state.email)),
                const SizedBox(height: 20),

                Card(
                  color: Colors.white,
                  elevation: 0,
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.calendar_month, color: purple),
                        title: const Text('My Bookings'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => openPage(context, 'My Bookings'),
                      ),
                      ListTile(
                        leading: Icon(Icons.credit_card, color: purple),
                        title: const Text('Payment Methods'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => openPage(context, 'Payment Methods'),
                      ),
                      SwitchListTile(
                        secondary: Icon(Icons.notifications, color: purple),
                        title: const Text('Notifications'),
                        activeColor: purple,
                        value: state.notifications,
                        onChanged: (value) {
                          context.read<ProfileCubit>().changeNotifications(value);
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.help_outline, color: purple),
                        title: const Text('Help & Support'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => openPage(context, 'Help & Support'),
                      ),
                      ListTile(
                        leading: Icon(Icons.info_outline, color: purple),
                        title: const Text('About the App'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => openPage(context, 'About the App'),
                      ),
                      // ListTile(
                      //   leading: const Icon(Icons.logout, color: Colors.red),
                      //   title: const Text('Log Out',
                      //       style: TextStyle(color: Colors.red)),
                      //   onTap: () => logout(context),
                      // ),
                      ListTile(
                        leading: const Icon(Icons.logout, color: Colors.red),
                        title: const Text('Log Out', style: TextStyle(color: Colors.red)),
                        onTap: () => logout(context),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
