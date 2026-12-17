
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileState {
  final String name;
  final String email;
  final String phone;
  final bool isLoading;

  ProfileState({
    this.name = '',
    this.email = '',
    this.phone = '',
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

    emit(ProfileState(
      name: state.name,
      email: state.email,
      phone: state.phone,
      isLoading: true,
    ));

    try {
      final doc = await userDoc.get();
      final data = doc.data() ?? {};

      emit(ProfileState(
        name: data['fullName'] ?? user!.displayName ?? '',
        email: data['email'] ?? user!.email ?? '',
        phone: data['phoneNumber'] ?? '',
      ));
    } catch (e) {
      emit(ProfileState(
        name: state.name,
        email: state.email,
        phone: state.phone,
      ));
    }
  }

  Future<bool> updateProfile(String name, String phone) async {
    if (user == null) return false;

    try {
      await userDoc.set({
        'fullName': name,
        'phoneNumber': phone,
      }, SetOptions(merge: true));

      emit(ProfileState(
        name: name,
        email: state.email,
        phone: phone,
      ));

      return true;
    } catch (e) {
      return false;
    }
  }
}
