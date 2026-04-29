import 'package:dartz/dartz.dart';
import 'package:movies_app/core/errors/failure.dart';
import 'package:movies_app/movies/domain/entities/movie.dart';
import 'package:movies_app/movies/domain/repos/movies_repo.dart';

class GetNowPlayingMovies {
  final MoviesRepo moviesRepo;

  GetNowPlayingMovies(this.moviesRepo);

  Future<Either<Failure, List<Movie>>> execute() {
    return moviesRepo.getNowPlayingMovies();
  }
}
