import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies_app/movies/domain/entities/movie.dart';
import 'package:movies_app/movies/presentation/widgets/movie_card.dart';

class MovieSearchSelection {
  final Movie movie;
  final String? heroTag;

  const MovieSearchSelection({
    required this.movie,
    required this.heroTag,
  });
}

class MoviesSearchDelegate extends SearchDelegate<MovieSearchSelection?> {
  final List<Movie> movies;

  MoviesSearchDelegate({required this.movies});

  @override
  String get searchFieldLabel => 'Search movies...';

  @override
  ThemeData appBarTheme(BuildContext context) {
    final base = Theme.of(context);
    return base.copyWith(
      scaffoldBackgroundColor: const Color(0xFF0F1016),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF141622),
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(color: Colors.white54, fontSize: 15.sp),
        border: InputBorder.none,
      ),
      textTheme: base.textTheme.apply(bodyColor: Colors.white),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          onPressed: () => query = '',
          icon: const Icon(Icons.clear),
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () => close(context, null),
      icon: const Icon(Icons.arrow_back),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _SearchResultsList(
      filteredMovies: _filterMovies(),
      query: query,
      onTapMovie: (movie, index) {
        close(
          context,
          MovieSearchSelection(
            movie: movie,
            heroTag: null,
          ),
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.trim().isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Text(
            'Type a movie title to start searching',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15.sp,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return _SearchResultsList(
      filteredMovies: _filterMovies(),
      query: query,
      onTapMovie: (movie, index) {
        close(
          context,
          MovieSearchSelection(
            movie: movie,
            heroTag: null,
          ),
        );
      },
    );
  }

  List<Movie> _filterMovies() {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return [];
    }

    return movies
        .where((movie) => movie.title.toLowerCase().contains(normalizedQuery))
        .toList();
  }
}

class _SearchResultsList extends StatelessWidget {
  final List<Movie> filteredMovies;
  final String query;
  final void Function(Movie movie, int index) onTapMovie;

  const _SearchResultsList({
    required this.filteredMovies,
    required this.query,
    required this.onTapMovie,
  });

  @override
  Widget build(BuildContext context) {
    if (filteredMovies.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Text(
            'No movies found for "$query"',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15.sp,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: filteredMovies.length,
      padding: EdgeInsets.only(top: 8.h, bottom: 12.h),
      itemBuilder: (context, index) {
        final movie = filteredMovies[index];
        return MovieCard(
          movie: movie,
          heroTag: null,
          onTap: () => onTapMovie(movie, index),
        );
      },
    );
  }
}
