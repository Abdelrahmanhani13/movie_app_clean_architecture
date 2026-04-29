import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies_app/core/services/service_locator.dart';
import 'package:movies_app/movies/presentation/controller/favorites/favorites_cubit.dart';
import 'package:movies_app/movies/presentation/controller/now_playing/now_playing_cubit.dart';
import 'package:movies_app/movies/presentation/controller/popular_movies/popular_movies_cubit.dart';
import 'package:movies_app/movies/presentation/controller/top_rated_movies/top_rated_movies_cubit.dart';
import 'package:movies_app/movies/presentation/pages/home_page.dart';

void main() {
  setupServiceLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<NowPlayingCubit>()),
        BlocProvider(create: (_) => sl<PopularMoviesCubit>()),
        BlocProvider(create: (_) => sl<TopRatedMoviesCubit>()),
        BlocProvider(create: (_) => sl<FavoritesCubit>()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Movies App',
          theme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: const Color(0xFF0F1016),
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.dark,
              surface: const Color(0xFF0F1016),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
          ),
          home: const HomePage(),
        ),
      ),
    );
  }
}
