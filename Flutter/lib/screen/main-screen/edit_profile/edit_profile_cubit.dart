import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../data/auth-repo/auth-repo.dart';
import 'edit_profile_state.dart';

@injectable
class EditProfileCubit extends Cubit<EditProfileState> {
  final AuthRepo authRepo;

  EditProfileCubit(this.authRepo) : super(EditProfileInitial());

  Future<void> updateProfile({
    required String username,
    required String name,
    required String nickname,
    required String phone,
    required String gender,
    required String dateOfBirth,
    required String email,
    File? photo,                  // ← optional photo file
  }) async {
    emit(EditProfileLoading());
    try {
      await authRepo.updateProfile(
        username:    username,
        name:        name,
        nickname:    nickname,
        phone:       phone,
        gender:      gender,
        dateOfBirth: dateOfBirth,
        email:       email,
        photo:       photo,
      );
      emit(EditProfileSuccess());
    } catch (e) {
      emit(EditProfileError(e.toString()));
    }
  }
}