import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies_app/movies/domain/entities/movie.dart';
import 'package:movies_app/movies/presentation/controller/favorites/favorites_cubit.dart';
import 'package:movies_app/movies/presentation/controller/favorites/favorites_state.dart';
import 'package:movies_app/movies/presentation/controller/now_playing/now_playing_cubit.dart';
import 'package:movies_app/movies/presentation/controller/now_playing/now_playing_state.dart';
import 'package:movies_app/movies/presentation/controller/popular_movies/popular_movies_cubit.dart';
import 'package:movies_app/movies/presentation/controller/popular_movies/popular_movies_state.dart';
import 'package:movies_app/movies/presentation/controller/top_rated_movies/top_rated_movies_cubit.dart';
import 'package:movies_app/movies/presentation/controller/top_rated_movies/top_rated_movies_state.dart';
import 'package:movies_app/movies/presentation/pages/movie_details_page.dart';
import 'package:movies_app/movies/presentation/pages/movies_search_delegate.dart';
import 'package:movies_app/movies/presentation/pages/favorites_page.dart';
import 'package:movies_app/movies/presentation/pages/movies_list_page.dart';
import 'package:movies_app/movies/presentation/widgets/app_error_widget.dart';
import 'package:movies_app/movies/presentation/widgets/app_loading_widget.dart';
import 'package:movies_app/movies/presentation/widgets/movie_card.dart';
import 'package:movies_app/movies/presentation/widgets/section_title.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<NowPlayingCubit>().fetchNowPlayingMovies();
    context.read<PopularMoviesCubit>().fetchPopularMovies();
    context.read<TopRatedMoviesCubit>().fetchTopRatedMovies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1016),
      appBar: AppBar(
        title: const Text('Discover Movies'),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const FavoritesPage()));
            },
            icon: const Icon(Icons.favorite_rounded),
          ),
          IconButton(
            onPressed: _openSearch,
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF141622), Color(0xFF0B0C13)],
            ),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle(title: 'Now Playing'),
                  SizedBox(height: 8.h),
                  const _NowPlayingSection(),
                  SizedBox(height: 16.h),
                  const _PopularSection(),
                  SizedBox(height: 16.h),
                  const _TopRatedSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openSearch() async {
    final movies = _collectLoadedMovies();
    final selection = await showSearch<MovieSearchSelection?>(
      context: context,
      delegate: MoviesSearchDelegate(movies: movies),
    );

    if (selection == null || !mounted) {
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MovieDetailsPage(
          movie: selection.movie,
          heroTag: selection.heroTag,
        ),
      ),
    );
  }

  List<Movie> _collectLoadedMovies() {
    final allMovies = <Movie>[];

    final nowPlayingState = context.read<NowPlayingCubit>().state;
    if (nowPlayingState is NowPlayingSuccess) {
      allMovies.addAll(nowPlayingState.movies);
    }

    final popularState = context.read<PopularMoviesCubit>().state;
    if (popularState is PopularMoviesSuccess) {
      allMovies.addAll(popularState.movies);
    }

    final topRatedState = context.read<TopRatedMoviesCubit>().state;
    if (topRatedState is TopRatedMoviesSuccess) {
      allMovies.addAll(topRatedState.movies);
    }

    final uniqueMoviesById = <int, Movie>{};
    for (final movie in allMovies) {
      uniqueMoviesById[movie.id] = movie;
    }

    return uniqueMoviesById.values.toList()
      ..sort((a, b) => b.voteAverage.compareTo(a.voteAverage));
  }
}

class _NowPlayingSection extends StatelessWidget {
  const _NowPlayingSection();

  void _openDetails(BuildContext context, Movie movie, String heroTag) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MovieDetailsPage(movie: movie, heroTag: heroTag),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170.h,
      child: BlocBuilder<NowPlayingCubit, NowPlayingState>(
        builder: (context, state) {
          if (state is NowPlayingLoading) {
            return const AppLoadingWidget();
          }

          if (state is NowPlayingError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () =>
                  context.read<NowPlayingCubit>().fetchNowPlayingMovies(),
            );
          }

          if (state is NowPlayingSuccess) {
            if (state.movies.isEmpty) {
              return const Center(child: Text('No movies found.'));
            }

            return BlocBuilder<FavoritesCubit, FavoritesState>(
              builder: (context, favoritesState) {
                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.movies.length,
                  itemBuilder: (_, index) {
                    final movie = state.movies[index];
                    final heroTag = 'now_playing_${movie.id}_$index';
                    return MovieCard(
                      movie: movie,
                      heroTag: heroTag,
                      type: MovieCardType.horizontalPoster,
                      isFavorite: favoritesState.isFavorite(movie.id),
                      onFavoriteTap: () =>
                          context.read<FavoritesCubit>().toggleFavorite(movie),
                      onTap: () => _openDetails(context, movie, heroTag),
                    );
                  },
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _PopularSection extends StatelessWidget {
  const _PopularSection();

  void _openDetails(BuildContext context, Movie movie, String heroTag) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MovieDetailsPage(movie: movie, heroTag: heroTag),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PopularMoviesCubit, PopularMoviesState>(
      builder: (context, state) {
        List<Movie> loadedMovies = [];
        if (state is PopularMoviesSuccess) {
          loadedMovies = state.movies;
        }

        void openSeeAll() {
          if (loadedMovies.isEmpty) {
            return;
          }
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MoviesListPage(
                title: 'Popular Movies',
                movies: loadedMovies,
                heroPrefix: 'popular_all',
              ),
            ),
          );
        }

        final sectionHeader = Padding(
          padding: EdgeInsets.only(bottom: 8.h),
          child: SectionTitle(
            title: 'Popular',
            showSeeAll: loadedMovies.isNotEmpty,
            onSeeAll: openSeeAll,
          ),
        );

        if (state is PopularMoviesLoading) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionHeader,
              const SizedBox(height: 170, child: AppLoadingWidget()),
            ],
          );
        }

        if (state is PopularMoviesError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionHeader,
              AppErrorWidget(
                message: state.message,
                onRetry: () =>
                    context.read<PopularMoviesCubit>().fetchPopularMovies(),
              ),
            ],
          );
        }

        if (state is PopularMoviesSuccess) {
          if (state.movies.isEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionHeader,
                const Center(child: Text('No movies found.')),
              ],
            );
          }

          return BlocBuilder<FavoritesCubit, FavoritesState>(
            builder: (context, favoritesState) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sectionHeader,
                  SizedBox(
                    height: 170.h,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.movies.length,
                      itemBuilder: (_, index) {
                        final movie = state.movies[index];
                        final heroTag = 'popular_${movie.id}_$index';
                        return MovieCard(
                          movie: movie,
                          heroTag: heroTag,
                          type: MovieCardType.horizontalPoster,
                          isFavorite: favoritesState.isFavorite(movie.id),
                          onFavoriteTap: () => context
                              .read<FavoritesCubit>()
                              .toggleFavorite(movie),
                          onTap: () => _openDetails(context, movie, heroTag),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _TopRatedSection extends StatelessWidget {
  const _TopRatedSection();

  void _openDetails(BuildContext context, Movie movie, String heroTag) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MovieDetailsPage(movie: movie, heroTag: heroTag),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TopRatedMoviesCubit, TopRatedMoviesState>(
      builder: (context, state) {
        List<Movie> loadedMovies = [];
        if (state is TopRatedMoviesSuccess) {
          loadedMovies = state.movies;
        }

        void openSeeAll() {
          if (loadedMovies.isEmpty) {
            return;
          }
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MoviesListPage(
                title: 'Top Rated Movies',
                movies: loadedMovies,
                heroPrefix: 'top_rated_all',
              ),
            ),
          );
        }

        final sectionHeader = Padding(
          padding: EdgeInsets.only(bottom: 8.h),
          child: SectionTitle(
            title: 'Top Rated',
            showSeeAll: loadedMovies.isNotEmpty,
            onSeeAll: openSeeAll,
          ),
        );

        if (state is TopRatedMoviesLoading) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionHeader,
              const SizedBox(height: 170, child: AppLoadingWidget()),
            ],
          );
        }

        if (state is TopRatedMoviesError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionHeader,
              AppErrorWidget(
                message: state.message,
                onRetry: () =>
                    context.read<TopRatedMoviesCubit>().fetchTopRatedMovies(),
              ),
            ],
          );
        }

        if (state is TopRatedMoviesSuccess) {
          if (state.movies.isEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionHeader,
                const Center(child: Text('No movies found.')),
              ],
            );
          }

          return BlocBuilder<FavoritesCubit, FavoritesState>(
            builder: (context, favoritesState) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  sectionHeader,
                  SizedBox(
                    height: 170.h,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.movies.length,
                      itemBuilder: (_, index) {
                        final movie = state.movies[index];
                        final heroTag = 'top_rated_${movie.id}_$index';
                        return MovieCard(
                          movie: movie,
                          heroTag: heroTag,
                          type: MovieCardType.horizontalPoster,
                          isFavorite: favoritesState.isFavorite(movie.id),
                          onFavoriteTap: () => context
                              .read<FavoritesCubit>()
                              .toggleFavorite(movie),
                          onTap: () => _openDetails(context, movie, heroTag),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
