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

class MovieDetailsPage extends StatelessWidget {
  static const imageBaseUrl = 'https://image.tmdb.org/t/p/w500';

  final Movie movie;
  final String? heroTag;

  const MovieDetailsPage({super.key, required this.movie, this.heroTag});

  @override
  Widget build(BuildContext context) {
    final imagePath = movie.backdropPath.trim();
    final imageUrl = imagePath.isNotEmpty ? '$imageBaseUrl$imagePath' : null;
    final recommendedMovies = _collectRecommendedMovies(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0F1016),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280.h,
            pinned: true,
            actions: [
              BlocBuilder<FavoritesCubit, FavoritesState>(
                builder: (context, state) {
                  final isFavorite = state.isFavorite(movie.id);
                  return IconButton(
                    onPressed: () =>
                        context.read<FavoritesCubit>().toggleFavorite(movie),
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFavorite ? Colors.redAccent : Colors.white,
                    ),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                movie.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15.sp),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (imageUrl != null)
                    Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const ColoredBox(
                          color: Color(0xFF1D1E27),
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: Colors.white70,
                          ),
                        );
                      },
                    )
                  else
                    const ColoredBox(
                      color: Color(0xFF1D1E27),
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.white70,
                      ),
                    ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.85),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 28.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _MetaChip(
                        icon: Icons.star_rate_rounded,
                        label: movie.voteAverage.toStringAsFixed(1),
                      ),
                      SizedBox(width: 10.w),
                      _MetaChip(
                        icon: Icons.calendar_month_rounded,
                        label: _releaseYear(movie.releaseDate),
                      ),
                      SizedBox(width: 10.w),
                      _MetaChip(
                        icon: Icons.people_alt_rounded,
                        label: '${movie.voteCount} votes',
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  _DetailsInfoRow(
                    title: 'Original Release Date',
                    value: movie.releaseDate.isEmpty
                        ? 'Unknown'
                        : movie.releaseDate,
                  ),

                  SizedBox(height: 16.h),

                  Text(
                    'Overview',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    movie.overview.isEmpty
                        ? 'No overview available for this movie.'
                        : movie.overview,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 14.sp,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    'Recommended Movies',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  if (recommendedMovies.isEmpty)
                    Text(
                      'No recommendations available right now.',
                      style: TextStyle(color: Colors.white70, fontSize: 14.sp),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: recommendedMovies.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10.w,
                        mainAxisSpacing: 10.h,
                        childAspectRatio: 0.55,
                      ),
                      itemBuilder: (context, index) {
                        final recommendedMovie = recommendedMovies[index];
                        return _RecommendedMovieTile(
                          movie: recommendedMovie,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    MovieDetailsPage(movie: recommendedMovie),
                              ),
                            );
                          },
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _releaseYear(String date) {
    if (date.trim().length >= 4) {
      return date.substring(0, 4);
    }
    return 'Unknown';
  }

  List<Movie> _collectRecommendedMovies(BuildContext context) {
    final collectedMovies = <Movie>[];

    final nowPlayingState = context.read<NowPlayingCubit>().state;
    if (nowPlayingState is NowPlayingSuccess) {
      collectedMovies.addAll(nowPlayingState.movies);
    }

    final popularState = context.read<PopularMoviesCubit>().state;
    if (popularState is PopularMoviesSuccess) {
      collectedMovies.addAll(popularState.movies);
    }

    final topRatedState = context.read<TopRatedMoviesCubit>().state;
    if (topRatedState is TopRatedMoviesSuccess) {
      collectedMovies.addAll(topRatedState.movies);
    }

    final uniqueMovies = <int, Movie>{};
    for (final item in collectedMovies) {
      if (item.id != movie.id) {
        uniqueMovies[item.id] = item;
      }
    }

    final sameGenre = <Movie>[];
    final otherMovies = <Movie>[];

    for (final item in uniqueMovies.values) {
      final hasCommonGenre = item.genreIds.any(movie.genreIds.contains);
      if (hasCommonGenre) {
        sameGenre.add(item);
      } else {
        otherMovies.add(item);
      }
    }

    sameGenre.sort((a, b) => b.voteAverage.compareTo(a.voteAverage));
    otherMovies.sort((a, b) => b.voteAverage.compareTo(a.voteAverage));

    return [...sameGenre, ...otherMovies].take(8).toList();
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xFF212330),
        borderRadius: BorderRadius.circular(999.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16.sp, color: Colors.amber),
          SizedBox(width: 6.w),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsInfoRow extends StatelessWidget {
  final String title;
  final String value;

  const _DetailsInfoRow({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFF191B28),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: Colors.white70, fontSize: 13.sp),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendedMovieTile extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;

  const _RecommendedMovieTile({required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final imagePath = movie.backdropPath.trim();
    final imageUrl = imagePath.isNotEmpty
        ? '${MovieDetailsPage.imageBaseUrl}$imagePath'
        : null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1C29),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(14.r)),
              child: Container(
                height: 110.h,
                width: double.infinity,
                color: Colors.grey.shade800,
                child: imageUrl == null
                    ? const Icon(Icons.image_not_supported_outlined)
                    : Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.broken_image_outlined);
                        },
                      ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        size: 14.sp,
                        color: Colors.amber,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        movie.voteAverage.toStringAsFixed(1),
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
