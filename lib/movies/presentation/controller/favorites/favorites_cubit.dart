import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/movies/domain/entities/movie.dart';
import 'package:movies_app/movies/presentation/controller/favorites/favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit() : super(const FavoritesState());

  void toggleFavorite(Movie movie) {
    final updatedFavorites = List<Movie>.from(state.favorites);
    final index = updatedFavorites.indexWhere((item) => item.id == movie.id);

    if (index >= 0) {
      updatedFavorites.removeAt(index);
    } else {
      updatedFavorites.add(movie);
    }

    emit(FavoritesState(favorites: updatedFavorites));
  }

  void removeFavorite(int movieId) {
    final updatedFavorites = state.favorites
        .where((movie) => movie.id != movieId)
        .toList();
    emit(FavoritesState(favorites: updatedFavorites));
  }
}
