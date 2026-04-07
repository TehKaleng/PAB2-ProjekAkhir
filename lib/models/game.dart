class Game {
  final int id;
  final String title;
  final String platform;
  final String genre;
  final double rating;
  final String imageAsset;
  final String reviewText;
  final List<String> imageUrls;
  bool isFavorite;

  Game({
    required this.id,
    required this.title,
    required this.platform,
    required this.genre,
    required this.rating,
    required this.imageAsset,
    required this.reviewText,
    required this.imageUrls,
    this.isFavorite = false,
  });
}
