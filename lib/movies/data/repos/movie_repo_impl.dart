import 'package:dartz/dartz.dart';
import 'package:movies_app/core/errors/failure.dart';
import 'package:movies_app/movies/data/datasource/remote_movie_data_source.dart';
import 'package:movies_app/movies/domain/entities/movie.dart';
import 'package:movies_app/movies/domain/repos/movies_repo.dart';

class MovieRepoImpl extends MoviesRepo {
  final RemoteMovieDataSource remoteMovieDataSource;

  MovieRepoImpl(this.remoteMovieDataSource);
  @override
  Future<Either<Failure, List<Movie>>> getNowPlayingMovies() async {
    return await remoteMovieDataSource.getNowPlayingMovies();
  }

  @override
  Future<Either<Failure, List<Movie>>> getPopularMovies() async {
    return remoteMovieDataSource.getPopularMovies();
  }

  @override
  Future<Either<Failure, List<Movie>>> getTopRatedMovies() async {
    return remoteMovieDataSource.getTopRatedMovies();
  }
}
