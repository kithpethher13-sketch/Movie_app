import 'package:flutter/material.dart';
import 'package:movie_app/api_service.dart' show ApiService;
import "../services/api_service.dart";

class DetailScreen extends StatefulWidget {
  final dynamic movie;
  const DetailScreen({super.key, required this.movie});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final ApiService _api = ApiService();
  late Future<Map<String, dynamic>> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = _api.getMovieDetail(widget.movie['id'] as int);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: FutureBuilder<Map<String, dynamic>>(
        future: _detailFuture,
        builder: (context, snap) {
          // Use basic movie data while loading
          final movie = snap.data ?? widget.movie as Map<String, dynamic>;

          // Resolve image URLs – mock data uses full http URLs directly
          final rawBackdrop = movie['backdrop_path'] as String?;
          final rawPoster = movie['poster_path'] as String?;
          final backdropUrl = rawBackdrop != null && rawBackdrop.startsWith('http')
              ? rawBackdrop
              : ApiService.backdropUrl(rawBackdrop);
          final posterUrl = rawPoster != null && rawPoster.startsWith('http')
              ? rawPoster
              : ApiService.posterUrl(rawPoster);
          final title = movie['title'] ?? 'Unknown';
          final overview = movie['overview'] ?? 'No description available.';
          final rating = (movie['vote_average'] as num?)?.toStringAsFixed(1) ?? '-';
          final releaseDate = movie['release_date'] ?? '';
          final runtime = movie['runtime'];
          final genres = (movie['genres'] as List<dynamic>?)
              ?.map((g) => g['name'] as String)
              .toList() ?? [];
          final cast = (movie['credits']?['cast'] as List<dynamic>?)
              ?.take(10)
              .toList() ?? [];
          final tagline = movie['tagline'] as String?;

          return CustomScrollView(
            slivers: [
              // ── Backdrop AppBar ──────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFE50914),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      backdropUrl.isNotEmpty
                          ? Image.network(backdropUrl, fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  Container(color: Colors.grey[900]))
                          : Container(color: Colors.grey[900]),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.2),
                              Colors.black.withOpacity(0.8),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Movie Info ───────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Poster + Meta
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Poster
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: posterUrl.isNotEmpty
                                ? Image.network(posterUrl,
                                    width: 110, height: 160, fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _posterPlaceholder())
                                : _posterPlaceholder(),
                          ),
                          const SizedBox(width: 16),
                          // Meta
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title,
                                    style: const TextStyle(
                                        fontSize: 20, fontWeight: FontWeight.bold)),
                                if (tagline != null && tagline.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(tagline,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[500],
                                          fontStyle: FontStyle.italic)),
                                ],
                                const SizedBox(height: 10),
                                _MetaRow(icon: Icons.star_rounded, color: Colors.amber,
                                    label: '$rating / 10'),
                                const SizedBox(height: 6),
                                _MetaRow(icon: Icons.calendar_today_outlined,
                                    color: Colors.blueGrey, label: releaseDate),
                                if (runtime != null) ...[
                                  const SizedBox(height: 6),
                                  _MetaRow(icon: Icons.access_time,
                                      color: Colors.teal, label: '${runtime}m'),
                                ],
                                if (snap.connectionState == ConnectionState.waiting)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 10),
                                    child: SizedBox(
                                      width: 18, height: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Color(0xFFE50914)),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Genres
                      if (genres.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8, runSpacing: 8,
                          children: genres.map((g) => _GenreChip(label: g)).toList(),
                        ),
                      ],

                      // Overview
                      const SizedBox(height: 20),
                      const Text('Overview',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(overview,
                          style: TextStyle(
                              fontSize: 14, height: 1.6, color: Colors.grey[600])),

                      // Cast
                      if (cast.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        const Text('Cast',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 110,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: cast.length,
                            itemBuilder: (context, i) => _CastCard(actor: cast[i]),
                          ),
                        ),
                      ],

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _posterPlaceholder() => Container(
      width: 110, height: 160,
      color: Colors.grey[800],
      child: const Icon(Icons.movie, size: 40, color: Colors.white54));
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  const _MetaRow({required this.icon, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 13)),
    ]);
  }
}

class _GenreChip extends StatelessWidget {
  final String label;
  const _GenreChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFE50914).withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE50914).withOpacity(0.4)),
      ),
      child: Text(label,
          style: const TextStyle(
              fontSize: 12,
              color: Color(0xFFE50914),
              fontWeight: FontWeight.w600)),
    );
  }
}

class _CastCard extends StatelessWidget {
  final dynamic actor;
  const _CastCard({required this.actor});

  @override
  Widget build(BuildContext context) {
    final profileUrl = actor['profile_path'] != null
        ? ApiService.posterUrl(actor['profile_path'], size: 'w92')
        : '';
    return Container(
      width: 70,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.grey[700],
            backgroundImage:
                profileUrl.isNotEmpty ? NetworkImage(profileUrl) : null,
            child: profileUrl.isEmpty
                ? const Icon(Icons.person, color: Colors.white54)
                : null,
          ),
          const SizedBox(height: 6),
          Text(actor['name'] ?? '',
              maxLines: 2,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}