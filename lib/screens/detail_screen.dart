import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/film.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DetailScreen extends StatefulWidget {
  final Film film;

  const DetailScreen({super.key, required this.film});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool isFavorite = false;
  bool isSignedIn = false;

  @override
  void initState() {
    super.initState();
    _checkSignedInStatus();
    _loadFavoriteStatus();
  }

  Future<void> _checkSignedInStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isSignedIn = prefs.getBool('isSignedIn') ?? false;
    });
  }

  Future<void> _loadFavoriteStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isFavorite = prefs.getBool('favorite_${widget.film.id}') ?? false;
    });
  }

  Future<void> _toggleFavorite() async {
    final prefs = await SharedPreferences.getInstance();

    if (!isSignedIn) {
      Navigator.pushNamed(context, '/signin');
      return;
    }

    setState(() {
      isFavorite = !isFavorite;
    });

    await prefs.setBool('favorite_${widget.film.id}', isFavorite);
  }

  void _showFullScreenImage(int index) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: CachedNetworkImage(
            imageUrl: widget.film.imageUrls[index],
            fit: BoxFit.cover,
            placeholder: (_, __) =>
                const Center(child: CircularProgressIndicator()),
            errorWidget: (_, __, ___) => const Icon(Icons.error),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // BACKGROUND
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.white, Color.fromARGB(255, 255, 224, 152)],
                stops: [0.0, 0.95],
              ),
            ),
          ),

          // CONTENT
          CustomScrollView(
            slivers: [
              // HEADER IMAGE
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                backgroundColor: Colors.transparent,
                leading: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 120, 214, 255).withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Hero(
                    tag: widget.film.id,
                    child: Image.asset(
                      widget.film.imageAsset,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

              // DETAIL
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // TITLE & FAVORITE
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.film.title,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: isFavorite ? Colors.pink : Colors.grey,
                            ),
                            onPressed: _toggleFavorite,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                    // ICONS
                      _InfoCard(
                        icon: Icons.calendar_today,
                        label: 'Year',
                        value: widget.film.year,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 10),
                      _InfoCard(
                        icon: Icons.category,
                        label: 'Genre',
                        value: widget.film.genre,
                        color: Colors.green,
                      ),
                      const SizedBox(height: 10),
                      _InfoCard(
                        icon: Icons.star,
                        label: 'Rating',
                        value: widget.film.rating.toString(),
                        color: Colors.amber,
                      ),

                      const SizedBox(height: 24),
                      const Divider(
                        color: Color.fromARGB(255, 133, 219, 255),
                        thickness: 1.5,
                        height: 24,
                      ),

                      const Text(
                        'Review',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color:  Color.fromARGB(255, 0, 142, 203),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // TEXT
                      Text(
                        widget.film.reviewText,
                        style: const TextStyle(fontSize: 15, height: 1.6),
                      ),

                      const SizedBox(height: 24),
                      const Divider(
                        color: Color.fromARGB(255, 133, 219, 255),
                        thickness: 1.5,
                        height: 24,
                      ),

                    //IMAGE
                      const Text(
                        'Images',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 0, 142, 203),
                        ),
                      ),
                      const SizedBox(height: 10),

                      SizedBox(
                        height: 110,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: widget.film.imageUrls.length,
                          itemBuilder: (context, index) {
                            return GestureDetector(
                              onTap: () => _showFullScreenImage(index),
                              child: Container(
                                margin: const EdgeInsets.only(right: 10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: CachedNetworkImage(
                                    imageUrl: widget.film.imageUrls[index],
                                    width: 140,
                                    height: 110,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 30),
                       const Text(
                        'Tap untuk memperbesar',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// INFO CARD
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

