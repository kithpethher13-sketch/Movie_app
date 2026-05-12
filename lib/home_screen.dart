import 'package:flutter/material.dart';
import 'package:movie_app/api_service.dart' show ApiService;
import 'package:movie_app/theme_provider.dart';
import 'package:provider/provider.dart';

import '../services/api_service.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();

  late Future<List<dynamic>> _trendingFuture;
  late Future<List<dynamic>> _nowPlayingFuture;
  late Future<List<dynamic>> _topRatedFuture;

  @override
  void initState() {
    super.initState();
    _trendingFuture = _api.getTrending();
    _nowPlayingFuture = _api.getNowPlaying();
    _topRatedFuture = _api.getTopRated();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('🎬 Merl_rg_sex_ot'),
        actions: [
          IconButton(
            tooltip: isDark ? 'Light Mode' : 'Dark Mode',
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Icon(
                isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                key: ValueKey(isDark),
                color: Colors.white,
              ),
            ),
            onPressed: () => context.read<ThemeProvider>().toggleTheme(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: const Color(0xFFE50914),
        onRefresh: () async {
          setState(() {
            _trendingFuture = _api.getTrending();
            _nowPlayingFuture = _api.getNowPlaying();
            _topRatedFuture = _api.getTopRated();
          });
        },
        child: ListView(
          children: [
            // ── Trending Hero Carousel ───────────────────────────────────────
            _SectionHeader(title: '🔥 Trending This Week'),
            FutureBuilder<List<dynamic>>(
              future: _trendingFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const _HorizontalSkeleton(height: 220);
                }
                if (snap.hasError || !snap.hasData) {
                  return _ErrorTile(message: snap.error.toString());
                }
                final movies = snap.data!;
                return SizedBox(
                  height: 220,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: movies.length,
                    itemBuilder: (context, i) =>
                        _HeroCard(movie: movies[i]),
                  ),
                );
              },
            ),

            const SizedBox(height: 8),

            // ── Now Playing ──────────────────────────────────────────────────
            _SectionHeader(title: '🎥 Now Playing'),
            FutureBuilder<List<dynamic>>(
              future: _nowPlayingFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const _HorizontalSkeleton(height: 170);
                }
                if (snap.hasError || !snap.hasData) {
                  return _ErrorTile(message: snap.error.toString());
                }
                return SizedBox(
                  height: 170,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: snap.data!.length,
                    itemBuilder: (context, i) =>
                        _PosterCard(movie: snap.data![i]),
                  ),
                );
              },
            ),

            const SizedBox(height: 8),

            // ── Top Rated ────────────────────────────────────────────────────
            _SectionHeader(title: '⭐ Top Rated'),
            FutureBuilder<List<dynamic>>(
              future: _topRatedFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const _VerticalSkeleton();
                }
                if (snap.hasError || !snap.hasData) {
                  return _ErrorTile(message: snap.error.toString());
                }
                final movies = snap.data!;
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: movies.length > 10 ? 10 : movies.length,
                  itemBuilder: (context, i) => _MovieListTile(movie: movies[i]),
                );
              },
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ── Widgets ───────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final dynamic movie;
  const _HeroCard({required this.movie});

  @override
  Widget build(BuildContext context) {
    final rawPath = (movie['backdrop_path'] ?? movie['poster_path']) as String?;
    final url = rawPath != null && rawPath.startsWith('http')
        ? rawPath
        : ApiService.posterUrl(rawPath, size: 'w500');
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => DetailScreen(movie: movie))),
      child: Container(
        width: 300,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              url.isNotEmpty
                  ? Image.network(url, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder())
                  : _placeholder(),
              // gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.75)],
                  ),
                ),
              ),
              Positioned(
                bottom: 12, left: 12, right: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(movie['title'] ?? '',
                        maxLines: 2,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        (movie['vote_average'] as num?)?.toStringAsFixed(1) ?? '-',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder() => Container(color: Colors.grey[800],
      child: const Icon(Icons.movie, color: Colors.white54, size: 48));
}

class _PosterCard extends StatelessWidget {
  final dynamic movie;
  const _PosterCard({required this.movie});

  @override
  Widget build(BuildContext context) {
    final rawPath = movie['poster_path'] as String?;
    final url = rawPath != null && rawPath.startsWith('http')
        ? rawPath
        : ApiService.posterUrl(rawPath);
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => DetailScreen(movie: movie))),
      child: Container(
        width: 105,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: url.isNotEmpty
                    ? Image.network(url, fit: BoxFit.cover, width: double.infinity,
                        errorBuilder: (_, __, ___) => Container(
                            color: Colors.grey[800],
                            child: const Icon(Icons.movie, color: Colors.white54)))
                    : Container(color: Colors.grey[800],
                        child: const Icon(Icons.movie, color: Colors.white54)),
              ),
            ),
            const SizedBox(height: 6),
            Text(movie['title'] ?? '',
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _MovieListTile extends StatelessWidget {
  final dynamic movie;
  const _MovieListTile({required this.movie});

  @override
  Widget build(BuildContext context) {
    final rawPath = movie['poster_path'] as String?;
    final url = rawPath != null && rawPath.startsWith('http')
        ? rawPath
        : ApiService.posterUrl(rawPath, size: 'w92');
    final rating = (movie['vote_average'] as num?)?.toStringAsFixed(1) ?? '-';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => DetailScreen(movie: movie))),
        contentPadding: const EdgeInsets.all(10),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: url.isNotEmpty
              ? Image.network(url, width: 48, height: 68, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _iconBox())
              : _iconBox(),
        ),
        title: Text(movie['title'] ?? '',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Row(children: [
          const Icon(Icons.star, color: Colors.amber, size: 13),
          const SizedBox(width: 4),
          Text(rating, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 12),
          Text(movie['release_date'] ?? '',
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ]),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  Widget _iconBox() => Container(
      width: 48, height: 68, color: Colors.grey[700],
      child: const Icon(Icons.movie, color: Colors.white54));
}

class _HorizontalSkeleton extends StatelessWidget {
  final double height;
  const _HorizontalSkeleton({required this.height});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final skeletonColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 5,
        itemBuilder: (_, __) => Container(
          width: height == 220 ? 300 : 105,
          margin: const EdgeInsets.only(right: 14),
          decoration: BoxDecoration(
            color: skeletonColor,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class _VerticalSkeleton extends StatelessWidget {
  const _VerticalSkeleton();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final skeletonColor = isDark ? Colors.grey[800]! : Colors.grey[300]!;
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 5,
      itemBuilder: (_, __) => Container(
        height: 80,
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: skeletonColor,
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}

class _ErrorTile extends StatelessWidget {
  final String message;
  const _ErrorTile({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        const Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
        const SizedBox(width: 8),
        Expanded(child: Text(message,
            style: const TextStyle(color: Colors.redAccent, fontSize: 13))),
      ]),
    );
  }
}