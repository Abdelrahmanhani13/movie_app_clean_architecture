import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies_app/movies/presentation/controller/favorites/favorites_cubit.dart';
import 'package:movies_app/movies/presentation/controller/favorites/favorites_state.dart';
import 'package:movies_app/movies/presentation/pages/movie_details_page.dart';
import 'package:movies_app/movies/presentation/widgets/movie_card.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1016),
      appBar: AppBar(title: const Text('My Favorites')),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, state) {
          if (state.favorites.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Text(
                  'No favorite movies yet.\nTap the heart icon to add favorites.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 15.sp),
                ),
              ),
            );
          }

          return ListView.builder(
            itemCount: state.favorites.length,
            padding: EdgeInsets.symmetric(vertical: 8.h),
            itemBuilder: (context, index) {
              final movie = state.favorites[index];
              final heroTag = 'favorite_${movie.id}_$index';
              return MovieCard(
                movie: movie,
                heroTag: heroTag,
                isFavorite: true,
                onFavoriteTap: () =>
                    context.read<FavoritesCubit>().removeFavorite(movie.id),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          MovieDetailsPage(movie: movie, heroTag: heroTag),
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
