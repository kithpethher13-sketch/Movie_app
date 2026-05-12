import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // ─────────────────────────────────────────────────────────────────────────
  // PASTE your TMDB API key below (free at https://themoviedb.org/settings/api)
  // If left empty the app uses built-in mock data so it always works.
  // ─────────────────────────────────────────────────────────────────────────
  static const String _apiKey = ''; // ← put your key here, or leave blank

  static const String _baseUrl = 'https://api.themoviedb.org/3';
  static const String _imageBase = 'https://image.tmdb.org/t/p';

  static bool get _hasKey => _apiKey.isNotEmpty && _apiKey != 'YOUR_TMDB_API_KEY_HERE';

  // ── Image URL helpers ────────────────────────────────────────────────────
  static String posterUrl(String? path, {String size = 'w342'}) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path; // already full URL (mock)
    return '$_imageBase/$size$path';
  }

  static String backdropUrl(String? path, {String size = 'w780'}) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    return '$_imageBase/$size$path';
  }

  // ── Public methods ────────────────────────────────────────────────────────
  Future<List<dynamic>> getTrending() async {
    if (!_hasKey) return _mockMovies(label: 'Trending');
    return _fetchList(Uri.parse(
        '$_baseUrl/trending/movie/week?api_key=$_apiKey&language=en-US'));
  }

  Future<List<dynamic>> getNowPlaying() async {
    if (!_hasKey) return _mockMovies(label: 'Now Playing');
    return _fetchList(Uri.parse(
        '$_baseUrl/movie/now_playing?api_key=$_apiKey&language=en-US&page=1'));
  }

  Future<List<dynamic>> getTopRated() async {
    if (!_hasKey) return _mockMovies(label: 'Top Rated');
    return _fetchList(Uri.parse(
        '$_baseUrl/movie/top_rated?api_key=$_apiKey&language=en-US&page=1'));
  }

  Future<List<dynamic>> searchMovies(String query) async {
    if (!_hasKey) {
      return _mockMovies().where((m) =>
          (m['title'] as String).toLowerCase().contains(query.toLowerCase())).toList();
    }
    return _fetchList(Uri.parse(
        '$_baseUrl/search/movie?api_key=$_apiKey&query=${Uri.encodeComponent(query)}&language=en-US&page=1'));
  }

  Future<Map<String, dynamic>> getMovieDetail(int id) async {
    if (!_hasKey) {
      final movie = _mockMovies().firstWhere(
        (m) => m['id'] == id,
        orElse: () => _mockMovies().first,
      );
      return {
        ...movie,
        'genres': [
          {'id': 28, 'name': 'Action'},
          {'id': 12, 'name': 'Adventure'},
          {'id': 878, 'name': 'Sci-Fi'},
        ],
        'runtime': 136,
        'tagline': 'The adventure of a lifetime.',
        'credits': {
          'cast': List.generate(8, (i) => {
            'name': _castNames[i % _castNames.length],
            'character': 'Character ${i + 1}',
            'profile_path': null,
          }),
        },
      };
    }

    final response = await http.get(Uri.parse(
        '$_baseUrl/movie/$id?api_key=$_apiKey&language=en-US&append_to_response=credits,videos'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to load movie detail: ${response.statusCode}');
  }

  // ── Private helpers ───────────────────────────────────────────────────────
  Future<List<dynamic>> _fetchList(Uri uri) async {
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      return (jsonDecode(response.body)['results'] as List<dynamic>);
    } else if (response.statusCode == 401) {
      // Fall back to mock instead of throwing
      return _mockMovies();
    }
    throw Exception('Request failed: ${response.statusCode}');
  }

  // ── Mock Data (always works, no API key needed) ───────────────────────────
  static const List<String> _castNames = [
    'Emma Stone', 'Ryan Gosling', 'Timothée Chalamet', 'Zendaya',
    'Tom Hanks', 'Margot Robbie', 'Leonardo DiCaprio', 'Cate Blanchett',
  ];

  static List<Map<String, dynamic>> _mockMovies({String label = ''}) => [
    {
      'id': 1,
      'title': 'Interstellar',
      'overview': 'A team of explorers travel through a wormhole in space in an attempt to ensure humanity\'s survival as Earth faces an environmental crisis threatening all life.',
      'release_date': '2014-11-07',
      'vote_average': 8.6,
      'vote_count': 32000,
      'poster_path': 'https://m.media-amazon.com/images/M/MV5BZjdkOTU3MDktN2IxOS00OGEyLWFmMjktY2FiMmZkNWIyODZiXkEyXkFqcGdeQXVyMTMxODk2OTU@._V1_SX300.jpg',
      'backdrop_path': 'https://image.tmdb.org/t/p/w780/rAiYTfKGqDCRbr5yjVGbZKNFNPM.jpg',
      'genre_ids': [12, 18, 878],
    },
    {
      'id': 2,
      'title': 'The Dark Knight',
      'overview': 'When the menace known as the Joker wreaks havoc and chaos on the people of Gotham, Batman must accept one of the greatest psychological and physical tests of his ability to fight injustice.',
      'release_date': '2008-07-18',
      'vote_average': 9.0,
      'vote_count': 30000,
      'poster_path': 'https://m.media-amazon.com/images/M/MV5BMTMxNTMwODM0NF5BMl5BanBnXkFtZTcwODAyMTk2Mw@@._V1_SX300.jpg',
      'backdrop_path': 'https://image.tmdb.org/t/p/w780/hkBaDkMWbLaf8B1lsWsKX7Ew3Xq.jpg',
      'genre_ids': [28, 80, 18],
    },
    {
      'id': 3,
      'title': 'Inception',
      'overview': 'A thief who steals corporate secrets through the use of dream-sharing technology is given the inverse task of planting an idea into the mind of a C.E.O.',
      'release_date': '2010-07-16',
      'vote_average': 8.8,
      'vote_count': 35000,
      'poster_path': 'https://m.media-amazon.com/images/M/MV5BMjAxMzY3NjcxNF5BMl5BanBnXkFtZTcwNTI5OTM0Mw@@._V1_SX300.jpg',
      'backdrop_path': 'https://image.tmdb.org/t/p/w780/s2bT29y0ngXxxu2IA8AOzzXTRhd.jpg',
      'genre_ids': [28, 12, 878],
    },
    {
      'id': 4,
      'title': 'The Godfather',
      'overview': 'The aging patriarch of an organized crime dynasty transfers control of his clandestine empire to his reluctant son.',
      'release_date': '1972-03-24',
      'vote_average': 9.2,
      'vote_count': 18000,
      'poster_path': 'https://m.media-amazon.com/images/M/MV5BM2MyNjYxNmUtYTAwNi00MTYxLWJmNWYtYzZlODY3ZTk3OTFlXkEyXkFqcGdeQXVyNzkwMjQ5NzM@._V1_SX300.jpg',
      'backdrop_path': 'https://image.tmdb.org/t/p/w780/tmU7GeKVybMWFButWEGl2M4GeiP.jpg',
      'genre_ids': [18, 80],
    },
    {
      'id': 5,
      'title': 'Pulp Fiction',
      'overview': 'The lives of two mob hitmen, a boxer, a gangster and his wife, and a pair of diner bandits intertwine in four tales of violence and redemption.',
      'release_date': '1994-10-14',
      'vote_average': 8.9,
      'vote_count': 25000,
      'poster_path': 'https://m.media-amazon.com/images/M/MV5BNGNhMDIzZTUtNTBlZi00MTRlLWFjM2ItYzViMjE3YzI5MjljXkEyXkFqcGdeQXVyNzkwMjQ5NzM@._V1_SX300.jpg',
      'backdrop_path': 'https://image.tmdb.org/t/p/w780/suaEOtk1N1sgg2MTM7oZd2cfVp3.jpg',
      'genre_ids': [18, 80],
    },
    {
      'id': 6,
      'title': 'Oppenheimer',
      'overview': 'The story of American scientist J. Robert Oppenheimer and his role in the development of the atomic bomb during World War II.',
      'release_date': '2023-07-21',
      'vote_average': 8.3,
      'vote_count': 12000,
      'poster_path': 'https://m.media-amazon.com/images/M/MV5BMDBmYTZjNjUtN2M1MS00MTQ2LTk2ODgtNzc2M2QyZGE5NTVjXkEyXkFqcGdeQXVyNzAwMjU2MTY@._V1_SX300.jpg',
      'backdrop_path': 'https://image.tmdb.org/t/p/w780/fm6KqXpkh7briKEv1VudM1sMh6b.jpg',
      'genre_ids': [18, 36],
    },
    {
      'id': 7,
      'title': 'Dune: Part Two',
      'overview': 'Paul Atreides unites with Chani and the Fremen while seeking revenge against the conspirators who destroyed his family.',
      'release_date': '2024-03-01',
      'vote_average': 8.5,
      'vote_count': 8000,
      'poster_path': 'https://m.media-amazon.com/images/M/MV5BN2QyZGU4ZDctOWMzMy00NTc5LThlOGQtODhmNDI1NmM0MzA2XkEyXkFqcGdeQXVyMDM2NDM2MQ@@._V1_SX300.jpg',
      'backdrop_path': 'https://image.tmdb.org/t/p/w780/xOMo8BRK7PfcJv9JCnx7s5hj0PX.jpg',
      'genre_ids': [12, 28, 878],
    },
    {
      'id': 8,
      'title': 'Spider-Man: No Way Home',
      'overview': 'With Spider-Man\'s identity now revealed, Peter asks Doctor Strange for help. When a spell goes wrong, dangerous foes from other worlds start to appear.',
      'release_date': '2021-12-17',
      'vote_average': 8.2,
      'vote_count': 22000,
      'poster_path': 'https://m.media-amazon.com/images/M/MV5BZWMyYzFjYTYtNTRjYi00OGExLWE2YzgtOGRmYjAxZTU3NzBiXkEyXkFqcGdeQXVyMzQ0MzA0NTM@._V1_SX300.jpg',
      'backdrop_path': 'https://image.tmdb.org/t/p/w780/14QbnygCuTO0vl7CAFmPf1fgZfV.jpg',
      'genre_ids': [28, 12, 14],
    },
    {
      'id': 9,
      'title': 'Avatar: The Way of Water',
      'overview': 'Jake Sully lives with his newfound family formed on the extrasolar moon Pandora. Once a familiar threat returns to finish what was previously started, Jake must work with Neytiri.',
      'release_date': '2022-12-16',
      'vote_average': 7.6,
      'vote_count': 9000,
      'poster_path': 'https://m.media-amazon.com/images/M/MV5BYjhiNjBlODctY2ZiOC00YjVlLWFlNzAtNTVhNzM1YjI1NzMxXkEyXkFqcGdeQXVyMjQxNTE1MDA@._V1_SX300.jpg',
      'backdrop_path': 'https://image.tmdb.org/t/p/w780/s16H6tpK2utvwpapmrhporMVrnS.jpg',
      'genre_ids': [28, 12, 14],
    },
    {
      'id': 10,
      'title': 'Everything Everywhere All at Once',
      'overview': 'A middle-aged Chinese immigrant is swept up into an insane adventure in which she alone can save existence by exploring other universes and connecting with the lives she could have led.',
      'release_date': '2022-03-25',
      'vote_average': 8.0,
      'vote_count': 11000,
      'poster_path': 'https://m.media-amazon.com/images/M/MV5BYTdiOTIyZTQtNmQ1OS00NjZlLWIyMTgtYzk5Y2M3ZDVmMDk1XkEyXkFqcGdeQXVyMTAzMDg4NzU0._V1_SX300.jpg',
      'backdrop_path': 'https://image.tmdb.org/t/p/w780/ss0Os3uWJfQAENILHZUdX8Tt1OC.jpg',
      'genre_ids': [28, 12, 18],
    },
  ];
}