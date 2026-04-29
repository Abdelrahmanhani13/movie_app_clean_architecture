import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:movies_app/core/errors/failure.dart';
import 'package:movies_app/core/utils/constants/constant.dart';
import 'package:movies_app/movies/data/models/movie_model.dart';

abstract class RemoteMovieDataSource {
  Future<Either<Failure, List<MovieModel>>> getNowPlayingMovies();
  Future<Either<Failure, List<MovieModel>>> getPopularMovies();
  Future<Either<Failure, List<MovieModel>>> getTopRatedMovies();
}

class RemoteMovieDataSourceImpl extends RemoteMovieDataSource {
  @override
  Future<Either<Failure, List<MovieModel>>> getNowPlayingMovies() async {
    try {
      final response = await Dio().get(
        '${Constant.baseUrl}/movie/now_playing?api_key=${Constant.apiKey}',
      );

      List<dynamic> movies = response.data['results'];

      return Right(
        movies
            .map((json) => MovieModel.fromJson(json as Map<String, dynamic>))
            .toList(),
      );
    } on Exception catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioException(e));
      }

      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<MovieModel>>> getPopularMovies() async {
    try {
      final response = await Dio().get(
        '${Constant.baseUrl}/movie/popular?api_key=${Constant.apiKey}',
      );

      List<dynamic> movies = response.data['results'];

      return Right(
        movies
            .map((json) => MovieModel.fromJson(json as Map<String, dynamic>))
            .toList(),
      );
    } on Exception catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioException(e));
      }

      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<MovieModel>>> getTopRatedMovies() async {
    try {
      final response = await Dio().get(
        '${Constant.baseUrl}/movie/top_rated?api_key=${Constant.apiKey}',
      );

      List<dynamic> movies = response.data['results'];

      return Right(
        movies
            .map((json) => MovieModel.fromJson(json as Map<String, dynamic>))
            .toList(),
      );
    } on Exception catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioException(e));
      }

      return Left(ServerFailure(e.toString()));
    }
  }
}
