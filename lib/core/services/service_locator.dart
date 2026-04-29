import 'package:get_it/get_it.dart';
import 'package:movies_app/movies/data/datasource/remote_movie_data_source.dart';
import 'package:movies_app/movies/data/repos/movie_repo_impl.dart';
import 'package:movies_app/movies/domain/repos/movies_repo.dart';
import 'package:movies_app/movies/domain/usecases/get_now_playing_movies.dart';
import 'package:movies_app/movies/domain/usecases/get_popular_movies.dart';
import 'package:movies_app/movies/domain/usecases/get_top_rated_movies.dart';
import 'package:movies_app/movies/presentation/controller/now_playing/now_playing_cubit.dart';
import 'package:movies_app/movies/presentation/controller/popular_movies/popular_movies_cubit.dart';
import 'package:movies_app/movies/presentation/controller/top_rated_movies/top_rated_movies_cubit.dart';
import 'package:movies_app/movies/presentation/controller/favorites/favorites_cubit.dart';

final sl = GetIt.instance;

void setupServiceLocator() {
  sl.registerLazySingleton<RemoteMovieDataSource>(
    () => RemoteMovieDataSourceImpl(),
  );

  sl.registerLazySingleton<MoviesRepo>(
    () => MovieRepoImpl(sl<RemoteMovieDataSource>()),
  );

  sl.registerLazySingleton(() => GetNowPlayingMovies(sl<MoviesRepo>()));
  sl.registerLazySingleton(() => GetPopularMovies(sl<MoviesRepo>()));
  sl.registerLazySingleton(() => GetTopRatedMovies(sl<MoviesRepo>()));

  sl.registerFactory(() => NowPlayingCubit(sl<GetNowPlayingMovies>()));
  sl.registerFactory(() => PopularMoviesCubit(sl<GetPopularMovies>()));
  sl.registerFactory(() => TopRatedMoviesCubit(sl<GetTopRatedMovies>()));
  sl.registerLazySingleton(() => FavoritesCubit());
}
