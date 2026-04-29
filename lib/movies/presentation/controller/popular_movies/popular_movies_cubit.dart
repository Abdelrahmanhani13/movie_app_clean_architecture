import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/movies/domain/usecases/get_popular_movies.dart';
import 'package:movies_app/movies/presentation/controller/popular_movies/popular_movies_state.dart';

class PopularMoviesCubit extends Cubit<PopularMoviesState> {
  final GetPopularMovies getPopularMovies;

  PopularMoviesCubit(this.getPopularMovies)
    : super(const PopularMoviesInitial());

  Future<void> fetchPopularMovies() async {
    emit(const PopularMoviesLoading());

    final result = await getPopularMovies.execute();

    result.fold(
      (failure) => emit(PopularMoviesError(failure.errmessage)),
      (movies) => emit(PopularMoviesSuccess(movies)),
    );
  }
}
