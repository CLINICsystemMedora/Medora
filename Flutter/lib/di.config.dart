// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i1;
import 'package:http/http.dart' as _i5;
import 'package:injectable/injectable.dart' as _i2;
import 'package:internet_connection_checker/internet_connection_checker.dart'
    as _i6;

import 'constant/base/base-state/base-state.dart' as _i3;
import 'constant/base/enums/base-screen-state.dart' as _i4;
import 'constant/sherd-perfrance/sherd-prefrance.dart' as _i9;
import 'data/auth-repo/auth-repo-impl.dart' as _i13;
import 'data/auth-repo/auth-repo.dart' as _i12;
import 'data/auth-repo/authremotdatasource/auth-remot-data-source-impl.dart'
    as _i11;
import 'data/auth-repo/authremotdatasource/auth-remot-data-source.dart' as _i10;
import 'data/main-repo/main-repo/main-remot-data-source/main-remot-data-source-impl.dart'
    as _i15;
import 'data/main-repo/main-repo/main-remot-data-source/main-remot-data-source.dart'
    as _i14;
import 'data/main-repo/main-repo/main-repo-impl.dart' as _i17;
import 'data/main-repo/main-repo/main-repo.dart' as _i16;
import 'data/prescription_repository/prescription_repository.dart' as _i7;
import 'screen/auth/forget-password/forget_password_viewmodel.dart' as _i20;
import 'screen/auth/forget-password/reset_password_viewmodel.dart' as _i25;
import 'screen/auth/forget-password/verify_code_viewmodel.dart' as _i26;
import 'screen/auth/login-screen/login-view-model.dart' as _i21;
import 'screen/auth/register-screen/register-view-model.dart' as _i24;
import 'screen/main-screen/edit_profile/edit_profile_cubit.dart' as _i18;
import 'screen/main-screen/favorites/favorite_cubit.dart' as _i19;
import 'screen/main-screen/prescription/prescription_cubit.dart' as _i22;
import 'screen/main-screen/prescription/prescription_viewmodel.dart' as _i8;
import 'screen/main-screen/search-screen/doctor_details_screen/doctor_details_cubit.dart'
    as _i28;
import 'screen/main-screen/search-screen/doctorViewModel.dart' as _i27;
import 'screen/main-screen/tabs/profile-tab/profile_cubit.dart' as _i23;
import 'third_party_packegs_modul.dart' as _i29;

extension GetItInjectableX on _i1.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i1.GetIt init({
    String? environment,
    _i2.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i2.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final thirdPartyPackagesModule = _$ThirdPartyPackagesModule();
    gh.factory<_i3.BaseState>(() => _i3.BaseState(
          errormassege: gh<String>(),
          state: gh<_i4.BaseScreenState>(),
        ));
    gh.lazySingleton<_i5.Client>(() => thirdPartyPackagesModule.client);
    gh.lazySingleton<_i6.InternetConnectionChecker>(
        () => thirdPartyPackagesModule.connectionChecker);
    gh.lazySingleton<_i7.PrescriptionRepository>(
        () => _i7.PrescriptionRepositoryImpl(gh<_i5.Client>()));
    gh.factory<_i8.PrescriptionViewModel>(
        () => _i8.PrescriptionViewModel(gh<_i7.PrescriptionRepository>()));
    gh.lazySingleton<_i9.SharedPreference>(() => _i9.SharedPreference());
    gh.factory<_i10.AuthRemotDataSource>(
        () => _i11.AuthRemotDataSourceImpl(gh<_i9.SharedPreference>()));
    gh.factory<_i12.AuthRepo>(() => _i13.AuthRepoImpl(
          gh<_i6.InternetConnectionChecker>(),
          gh<_i10.AuthRemotDataSource>(),
          gh<_i9.SharedPreference>(),
        ));
    gh.lazySingleton<_i14.DoctorRemoteDataSource>(
        () => _i15.DoctorRemoteDataSourceImpl(
              gh<_i5.Client>(),
              gh<_i6.InternetConnectionChecker>(),
              gh<_i9.SharedPreference>(),
            ));
    gh.lazySingleton<_i16.DoctorRepo>(
        () => _i17.DoctorRepoImpl(gh<_i14.DoctorRemoteDataSource>()));
    gh.factory<_i18.EditProfileCubit>(
        () => _i18.EditProfileCubit(gh<_i12.AuthRepo>()));
    gh.factory<_i19.FavoriteCubit>(
        () => _i19.FavoriteCubit(gh<_i16.DoctorRepo>()));
    gh.factory<_i20.ForgetPasswordViewModel>(
        () => _i20.ForgetPasswordViewModel(gh<_i12.AuthRepo>()));
    gh.factory<_i21.LoginViewModel>(
        () => _i21.LoginViewModel(gh<_i12.AuthRepo>()));
    gh.factory<_i22.PrescriptionCubit>(() => _i22.PrescriptionCubit(
          gh<_i7.PrescriptionRepository>(),
          gh<_i9.SharedPreference>(),
        ));
    gh.factory<_i23.ProfileCubit>(() => _i23.ProfileCubit(gh<_i12.AuthRepo>()));
    gh.factory<_i24.RegisterFillViewModel>(
        () => _i24.RegisterFillViewModel(gh<_i12.AuthRepo>()));
    gh.factory<_i25.ResetPasswordViewModel>(
        () => _i25.ResetPasswordViewModel(gh<_i12.AuthRepo>()));
    gh.factory<_i26.VerifyCodeViewModel>(
        () => _i26.VerifyCodeViewModel(gh<_i12.AuthRepo>()));
    gh.factory<_i27.DoctorCubit>(() => _i27.DoctorCubit(gh<_i16.DoctorRepo>()));
    gh.factory<_i28.DoctorDetailsCubit>(
        () => _i28.DoctorDetailsCubit(gh<_i16.DoctorRepo>()));
    return this;
  }
}

class _$ThirdPartyPackagesModule extends _i29.ThirdPartyPackagesModule {}
