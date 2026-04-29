import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies_app/movies/domain/entities/movie.dart';
import 'package:movies_app/movies/presentation/controller/favorites/favorites_cubit.dart';
import 'package:movies_app/movies/presentation/controller/favorites/favorites_state.dart';
import 'package:movies_app/movies/presentation/pages/movie_details_page.dart';
import 'package:movies_app/movies/presentation/widgets/movie_card.dart';

class MoviesListPage extends StatelessWidget {
  final String title;
  final List<Movie> movies;
  final String heroPrefix;

  const MoviesListPage({
    super.key,
    required this.title,
    required this.movies,
    required this.heroPrefix,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1016),
      appBar: AppBar(title: Text(title)),
      body: movies.isEmpty
          ? Center(
              child: Text(
                'No movies found.',
                style: TextStyle(color: Colors.white70, fontSize: 15.sp),
              ),
            )
          : BlocBuilder<FavoritesCubit, FavoritesState>(
              builder: (context, favoritesState) {
                return ListView.builder(
                  itemCount: movies.length,
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  itemBuilder: (context, index) {
                    final movie = movies[index];
                    final heroTag = '${heroPrefix}_${movie.id}_$index';
                    return MovieCard(
                      movie: movie,
                      heroTag: heroTag,
                      isFavorite: favoritesState.isFavorite(movie.id),
                      onFavoriteTap: () =>
                          context.read<FavoritesCubit>().toggleFavorite(movie),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MovieDetailsPage(
                              movie: movie,
                              heroTag: heroTag,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
    );
  }
}
