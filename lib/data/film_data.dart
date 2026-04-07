import '../models/film.dart';

final List<Film> filmList = [
  Film(
    id: 1,
    title: "Oppenheimer",
    year: "2023",
    genre: "Biography/Drama",
    rating: 8.3,
    imageAsset: 'assets/images/film1.jpg',
    reviewText: "Epic biographical thriller about J. Robert Oppenheimer and the Manhattan Project that created the first atomic bombs during World War II. Nolan delivers masterful storytelling with intense performances by Cillian Murphy.",
    imageUrls: [
      "https://i.pinimg.com/1200x/77/9d/a3/779da30964fb69b47c4f03138d482f9d.jpg",
    ],
    isFavorite: false,
  ),
  Film(
    id: 2,
    title: "Barbie",
    year: "2023",
    genre: "Comedy/Fantasy",
    rating: 6.8,
    imageAsset: 'assets/images/film2.jpg',
    reviewText: "Barbie and Ken leave the perfect world of Barbie Land for the real world, where they face unexpected challenges.",
    imageUrls: [
      "https://i.pinimg.com/736x/e8/92/9b/e8929bfe52f769365b0b988df0944bc0.jpg",
    ],
    isFavorite: false,
  ),
  Film(
    id: 3,
    title: "Dune: Part Two",
    year: "2024",
    genre: "Science Fiction/Adventure",
    rating: 8.9,
    imageAsset: 'assets/images/film3.jpg',
    reviewText: "Paul Atreides unites with Chani and the Fremen while seeking revenge against those who destroyed his family.",
    imageUrls: [
      "https://i.pinimg.com/736x/1e/99/5a/1e995ae5e1efa2596325855b9333ebf4.jpg",
    ],
    isFavorite: false,
  ),
  Film(
    id: 4,
    title: "Poor Things",
    year: "2023",
    genre: "Comedy/Science Fiction",
    rating: 8.5,
    imageAsset: 'assets/images/film4.jpg',
    reviewText: "A young woman brought back to life discovers the wonders and horrors of the world in this surreal adventure.",
    imageUrls: [
      "https://i.pinimg.com/736x/c4/a1/66/c4a1662eec2aeb848ed172b3677eb02b.jpg",
    ],
    isFavorite: false,
  ),
  Film(
    id: 5,
    title: "Killers of the Flower Moon",
    year: "2023",
    genre: "Crime/Drama",
    rating: 7.6,
    imageAsset: 'assets/images/film5.jpg',
    reviewText: "An FBI agent investigates the murders of Osage Nation members after oil is discovered beneath their land.",
    imageUrls: [
      "https://i.pinimg.com/736x/e2/5f/ea/e25feae8c5d700af624caa68a641f33d.jpg",
    ],
    isFavorite: false,
  ),
  // Continue with more films...
];

