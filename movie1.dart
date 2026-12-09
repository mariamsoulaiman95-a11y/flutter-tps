import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const MovieCardScreen(),
    );
  }
}

class MovieCardScreen extends StatefulWidget {
  const MovieCardScreen({super.key});

  @override
  State<MovieCardScreen> createState() => _MovieCardScreenState();
}

class _MovieCardScreenState extends State<MovieCardScreen> {
  static const String baseUrl = "https://api.themoviedb.org/3";
  static const String apiKey = "cd80b992d8716b5cfc96efe94c94a400";

  String selectedMovieId = "550";
  Map<String, dynamic>? movieData;
  List popularMovies = [];

  @override
  void initState() {
    super.initState();
    fetchPopularMovies();
    fetchMovie();
  }

  Future<void> fetchPopularMovies() async {
    final url = Uri.parse(
      "$baseUrl/movie/popular?api_key=$apiKey&language=fr-FR&page=1",
    );
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> results = json.decode(response.body)["results"];
        setState(() {
          popularMovies = results
              .map(
                (movie) => {
              "id": movie["id"].toString(),
              "title": (movie["title"] ?? "Sans titre").toString(),
            },
          )
              .toList();
          if (popularMovies.isNotEmpty) {
            selectedMovieId = popularMovies[0]["id"]!;
          }
        });
        fetchMovie();
      } else {
        debugPrint("Erreur : ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Erreur : $e");
    }
  }

  Future<void> fetchMovie() async {
    final url = Uri.parse(
      "$baseUrl/movie/$selectedMovieId?api_key=$apiKey&language=fr-FR",
    );
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          movieData = json.decode(response.body);
        });
      } else {
        debugPrint("Erreur : ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Erreur : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Movies App")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              if (popularMovies.isNotEmpty)
                DropdownButton<String>(
                  value: selectedMovieId,
                  isExpanded: true,
                  items: popularMovies.map((movie) {
                    return DropdownMenuItem<String>(
                      value: movie["id"],
                      child: Text(movie["title"]!),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        selectedMovieId = newValue;
                      });
                      fetchMovie();
                    }
                  },
                ),
              const SizedBox(height: 20),
              movieData == null
                  ? const CircularProgressIndicator()
                  : MovieCard(movie: movieData!),
            ],
          ),
        ),
      ),
    );
  }
}

class MovieCard extends StatelessWidget {
  final Map<String, dynamic> movie;

  const MovieCard({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    final String title = movie["title"] ?? "Inconnu";
    final String overview = movie["overview"] ?? "Pas de description";
    final String? posterPath = movie["poster_path"];
    final String posterUrl = posterPath != null
        ? "https://image.tmdb.org/t/p/w500$posterPath"
        : "";

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 5,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            child: AspectRatio(
              aspectRatio: 2 / 3,
              child: posterUrl.isNotEmpty
                  ? Image.network(posterUrl, fit: BoxFit.cover)
                  : const Center(child: Icon(Icons.movie, size: 48)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  overview,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}