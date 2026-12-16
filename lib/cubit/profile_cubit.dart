import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileState {
  final String name;
  final String email;
  final bool notifications;
  final bool isLoading;

  ProfileState({
    this.name = '',
    this.email = '',
    this.notifications = true,
    this.isLoading = false,
  });
}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileState(isLoading: true)) {
    loadProfile(); 
  }

  final user = FirebaseAuth.instance.currentUser;

  DocumentReference<Map<String, dynamic>> get userDoc =>
      FirebaseFirestore.instance.collection('users').doc(user!.uid);

  Future<void> loadProfile() async {
    if (user == null) {
      emit(ProfileState());
      return;
    }

    final data = (await userDoc.get()).data() ?? {};

    emit(ProfileState(
      name: data['fullName'] ?? user!.displayName ?? '',
      email: data['email'] ?? user!.email ?? '',
      notifications: data['notifications'] ?? true,
    ));
  }

  Future<void> changeNotifications(bool value) async {
    emit(ProfileState(
      name: state.name,
      email: state.email,
      notifications: value,
    ));

    await userDoc.set({'notifications': value}, SetOptions(merge: true));
  }
}
