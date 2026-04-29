import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies_app/movies/domain/entities/movie.dart';

enum MovieCardType { horizontalPoster, verticalTile }

class MovieCard extends StatelessWidget {
  static const _baseImageUrl = 'https://image.tmdb.org/t/p/w500';

  final Movie movie;
  final MovieCardType type;
  final VoidCallback? onTap;
  final String? heroTag;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;

  const MovieCard({
    super.key,
    required this.movie,
    this.heroTag,
    this.type = MovieCardType.verticalTile,
    this.isFavorite = false,
    this.onFavoriteTap,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final imagePath = movie.backdropPath.trim();
    final imageUrl = imagePath.isNotEmpty ? '$_baseImageUrl$imagePath' : null;
    final isHorizontal = type == MovieCardType.horizontalPoster;

    return GestureDetector(
      onTap: onTap,
      child: isHorizontal
          ? _HorizontalMovieCard(
              movie: movie,
              imageUrl: imageUrl,
              heroTag: heroTag,
              isFavorite: isFavorite,
              onFavoriteTap: onFavoriteTap,
            )
          : _VerticalMovieCard(
              movie: movie,
              imageUrl: imageUrl,
              heroTag: heroTag,
              isFavorite: isFavorite,
              onFavoriteTap: onFavoriteTap,
            ),
    );
  }
}

class _HorizontalMovieCard extends StatelessWidget {
  final Movie movie;
  final String? imageUrl;
  final String? heroTag;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;

  const _HorizontalMovieCard({
    required this.movie,
    required this.imageUrl,
    required this.heroTag,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260.w,
      margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        color: const Color(0xFF1B1C25),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18.r),
            child: _HeroWrapper(
              heroTag: heroTag,
              child: _MoviePoster(imageUrl: imageUrl, width: 260.w, height: 160.h),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18.r),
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
          ),
          Positioned(
            left: 12.w,
            right: 12.w,
            bottom: 12.h,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                _RatingBadge(rating: movie.voteAverage),
              ],
            ),
          ),
          if (onFavoriteTap != null)
            Positioned(
              top: 10.h,
              right: 10.w,
              child: _FavoriteButton(
                isFavorite: isFavorite,
                onTap: onFavoriteTap!,
              ),
            ),
        ],
      ),
    );
  }
}

class _VerticalMovieCard extends StatelessWidget {
  final Movie movie;
  final String? imageUrl;
  final String? heroTag;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;

  const _VerticalMovieCard({
    required this.movie,
    required this.imageUrl,
    required this.heroTag,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1C25),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: _HeroWrapper(
              heroTag: heroTag,
              child: _MoviePoster(
                imageUrl: imageUrl,
                width: 120.w,
                height: 84.h,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    _RatingBadge(rating: movie.voteAverage),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        movie.releaseDate.isEmpty ? 'Unknown date' : movie.releaseDate,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onFavoriteTap != null) ...[
            SizedBox(width: 8.w),
            _FavoriteButton(
              isFavorite: isFavorite,
              onTap: onFavoriteTap!,
            ),
          ],
        ],
      ),
    );
  }
}

class _MoviePoster extends StatelessWidget {
  final String? imageUrl;
  final double width;
  final double height;

  const _MoviePoster({
    required this.imageUrl,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade300,
      child: imageUrl == null
          ? const Icon(Icons.image_not_supported_outlined)
          : Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.broken_image_outlined),
              loadingBuilder: (context, child, progress) {
                if (progress == null) {
                  return child;
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
    );
  }
}

class _HeroWrapper extends StatelessWidget {
  final String? heroTag;
  final Widget child;

  const _HeroWrapper({
    required this.heroTag,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return child;
  }
}

class _RatingBadge extends StatelessWidget {
  final double rating;

  const _RatingBadge({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, color: Colors.amber, size: 14.sp),
          SizedBox(width: 3.w),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              color: Colors.white,
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback onTap;

  const _FavoriteButton({
    required this.isFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(6.w),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.45),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isFavorite ? Colors.redAccent : Colors.white,
          size: 18.sp,
        ),
      ),
    );
  }
}
