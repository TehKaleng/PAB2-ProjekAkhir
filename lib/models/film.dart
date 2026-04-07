class Film {
  final int id;
  final String title;
  final String year;
  final String genre;
  final double rating;
  final String imageAsset;
  final String reviewText;
  final List<String> imageUrls;
  bool isFavorite;

  Film({
    required this.id,
    required this.title,
    required this.year,
    required this.genre,
    required this.rating,
    required this.imageAsset,
    required this.reviewText,
    required this.imageUrls,
    this.isFavorite = false,
  });
}
