import 'dart:async';
import 'package:flutter/material.dart';
import 'package:movie_app/api_service.dart' show ApiService;
import '../services/api_service.dart';
import 'detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final ApiService _api = ApiService();
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  List<dynamic> _results = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _lastQuery = '';
  Timer? _debounce;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      setState(() { _results = []; _errorMessage = null; _isLoading = false; });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 500), () => _search(query.trim()));
  }

  Future<void> _search(String query) async {
    if (query == _lastQuery) return;
    _lastQuery = query;

    setState(() { _isLoading = true; _errorMessage = null; });

    try {
      final results = await _api.searchMovies(query);
      if (!mounted) return;
      setState(() {
        _results = results;
        if (results.isEmpty) _errorMessage = 'No results for "$query"';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Failed to fetch. Check your API key.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _clear() {
    _controller.clear();
    _lastQuery = '';
    setState(() { _results = []; _errorMessage = null; });
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          // ── Search Input ───────────────────────────────────────────────────
          Container(
            color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFE50914),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search for movies...',
                hintStyle: const TextStyle(color: Colors.white60),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white70),
                        onPressed: _clear,
                      )
                    : null,
                filled: true,
                fillColor: Colors.white.withOpacity(0.2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onChanged: _onChanged,
              textInputAction: TextInputAction.search,
              onSubmitted: (v) => _search(v.trim()),
            ),
          ),

          // ── Results ────────────────────────────────────────────────────────
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFE50914)))
                : _errorMessage != null
                    ? _EmptyState(message: _errorMessage!, icon: Icons.search_off)
                    : _results.isEmpty
                        ? const _EmptyState(
                            message: 'Type a movie title to search',
                            icon: Icons.movie_filter_outlined)
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            itemCount: _results.length,
                            itemBuilder: (context, i) {
                              final movie = _results[i];
                              final rawPath = movie['poster_path'] as String?;
                              final url = rawPath != null && rawPath.startsWith('http')
                                  ? rawPath
                                  : ApiService.posterUrl(rawPath, size: 'w92');
                              final rating = (movie['vote_average'] as num?)
                                      ?.toStringAsFixed(1) ??
                                  '-';
                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(10),
                                  onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              DetailScreen(movie: movie))),
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: url.isNotEmpty
                                        ? Image.network(url,
                                            width: 48,
                                            height: 68,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                _poster())
                                        : _poster(),
                                  ),
                                  title: Text(
                                    movie['title'] ?? 'Untitled',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Row(children: [
                                      const Icon(Icons.star,
                                          color: Colors.amber, size: 13),
                                      const SizedBox(width: 4),
                                      Text(rating,
                                          style: const TextStyle(fontSize: 12)),
                                      const SizedBox(width: 10),
                                      Text(
                                        movie['release_date'] ?? '',
                                        style: const TextStyle(
                                            fontSize: 12, color: Colors.grey),
                                      ),
                                    ]),
                                  ),
                                  trailing:
                                      const Icon(Icons.chevron_right, size: 20),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Widget _poster() => Container(
      width: 48,
      height: 68,
      color: Colors.grey[700],
      child: const Icon(Icons.movie, color: Colors.white54, size: 24));
}

class _EmptyState extends StatelessWidget {
  final String message;
  final IconData icon;
  const _EmptyState({required this.message, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text(message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500], fontSize: 15)),
        ],
      ),
    );
  }
}