import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/movies/domain/usecases/get_now_playing_movies.dart';
import 'package:movies_app/movies/presentation/controller/now_playing/now_playing_state.dart';

class NowPlayingCubit extends Cubit<NowPlayingState> {
  final GetNowPlayingMovies getNowPlayingMovies;

  NowPlayingCubit(this.getNowPlayingMovies) : super(const NowPlayingInitial());

  Future<void> fetchNowPlayingMovies() async {
    emit(const NowPlayingLoading());

    final result = await getNowPlayingMovies.execute();

    result.fold(
      (failure) => emit(NowPlayingError(failure.errmessage)),
      (movies) => emit(NowPlayingSuccess(movies)),
    );
  }
}
