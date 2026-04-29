import 'package:equatable/equatable.dart';
import 'package:movies_app/movies/domain/entities/movie.dart';

class FavoritesState extends Equatable {
  final List<Movie> favorites;

  const FavoritesState({this.favorites = const []});

  bool isFavorite(int movieId) {
    return favorites.any((movie) => movie.id == movieId);
  }

  @override
  List<Object?> get props => [favorites];
}
