// lib/screen/auth/verify-password/verify_code_viewmodel.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../constant/base/base-state/base-state.dart';
import '../../../constant/base/enums/base-screen-state.dart';
import '../../../data/auth-repo/auth-repo.dart';

@injectable
class VerifyCodeViewModel extends Cubit<BaseState> {
  final AuthRepo authRepo;
  VerifyCodeViewModel(this.authRepo) : super(BaseState());

  String email = "";
  String code = "";

  Future<void> verifyCode() async {
    if (code.length != 6) return;
    try {
      emit(BaseState(state: BaseScreenState.loading));
      await authRepo.verifyResetCode(email, code);
      emit(BaseState(state: BaseScreenState.success));

    } catch (e) {
      emit(BaseState(state: BaseScreenState.failuer, errormassege: e.toString()));
    }
  }

  Future<void> resendCode() async {
    try {
      emit(BaseState(state: BaseScreenState.loading));
      await authRepo.forgotPassword(email);
      emit(BaseState(state: BaseScreenState.success));
    } catch (e) {
      emit(BaseState(state: BaseScreenState.failuer, errormassege: e.toString()));
    }
  }
}
