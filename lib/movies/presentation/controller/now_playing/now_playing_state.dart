import 'package:equatable/equatable.dart';
import 'package:movies_app/movies/domain/entities/movie.dart';

abstract class NowPlayingState extends Equatable {
  const NowPlayingState();

  @override
  List<Object?> get props => [];
}

class NowPlayingInitial extends NowPlayingState {
  const NowPlayingInitial();
}

class NowPlayingLoading extends NowPlayingState {
  const NowPlayingLoading();
}

class NowPlayingSuccess extends NowPlayingState {
  final List<Movie> movies;

  const NowPlayingSuccess(this.movies);

  @override
  List<Object?> get props => [movies];
}

class NowPlayingError extends NowPlayingState {
  final String message;

  const NowPlayingError(this.message);

  @override
  List<Object?> get props => [message];
}
