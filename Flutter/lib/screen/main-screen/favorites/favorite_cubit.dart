import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../data/main-repo/main-repo/main-repo.dart';
import 'favorite_state.dart';

@injectable
class FavoriteCubit extends Cubit<FavoriteState> {
  final DoctorRepo repo;

  FavoriteCubit(this.repo) : super(FavoriteInitial());

  Future<void> getFavorites() async {
    emit(FavoriteLoading());
    try {
      final doctors = await repo.getFavorites();
      emit(FavoriteSuccess(doctors));
    } catch (e) {
      emit(FavoriteError(e.toString()));
    }
  }

  Future<void> toggleFavorite(String doctorId, bool isFav) async {
    try {
      if (isFav) {
        await repo.removeFavorite(doctorId);
      } else {
        await repo.addToFavorite(doctorId);
      }
      getFavorites();
    } catch (e) {
      emit(FavoriteError(e.toString()));
    }
  }
  
}