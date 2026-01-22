import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// ------------------------------------
// 1. Veri Modeli ve SqfLite Dönüşümleri
// ------------------------------------
class Movie {
  final int id;
  final String name;
  final String emoji1;
  final String emoji2;
  final String emoji3;

  Movie({
    required this.id,
    required this.name,
    required this.emoji1,
    required this.emoji2,
    required this.emoji3,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'emoji1': emoji1,
      'emoji2': emoji2,
      'emoji3': emoji3,
    };
  }

  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      id: map['id'],
      name: map['name'],
      emoji1: map['emoji1'],
      emoji2: map['emoji2'],
      emoji3: map['emoji3'],
    );
  }
}

// ------------------------------------
// 2. Veri Tabanı Yardımcı Sınıfı
// ------------------------------------
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB("movies.db");
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute("""
      CREATE TABLE movies (
        id INTEGER PRIMARY KEY,
        name TEXT,
        emoji1 TEXT,
        emoji2 TEXT,
        emoji3 TEXT
      )
    """);

    List<Movie> initialMovies = [
      Movie(id: 1, name: "Titanic", emoji1: "🚢", emoji2: "❄️", emoji3: "💔"),
      Movie(id: 2, name: "Avatar", emoji1: "🌌", emoji2: "💙", emoji3: "🏹"),
      Movie(id: 3, name: "The Matrix", emoji1: "🕶️", emoji2: "💊", emoji3: "💻"),
      Movie(id: 4, name: "Harry Potter", emoji1: "🧙‍♂️", emoji2: "✨", emoji3: "🪄"),
      Movie(id: 5, name: "Joker", emoji1: "🤡", emoji2: "🃏", emoji3: "🔫"),
      Movie(id: 6, name: "Up", emoji1: "🎈", emoji2: "🏡", emoji3: "👴"),
      Movie(id: 7, name: "Spider-Man", emoji1: "🕷️", emoji2: "🧑‍🦱", emoji3: "🏙️"),
      Movie(id: 8, name: "Frozen", emoji1: "❄️", emoji2: "👸", emoji3: "⛄"),
      Movie(id: 9, name: "Toy Story", emoji1: "🤠", emoji2: "🤖", emoji3: "🧸"),
      Movie(id: 10, name: "It", emoji1: "🤡", emoji2: "🎈", emoji3: "🩸"),
    ];

    for (var m in initialMovies) {
      await db.insert("movies", m.toMap());
    }
  }

  Future<List<Movie>> getMovies() async {
    final db = await instance.database;
    final result = await db.query("movies");
    return result.map((e) => Movie.fromMap(e)).toList();
  }
}

// ------------------------------------
// 3. Oyun Ekranı (Stateful Widget)
// ------------------------------------
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  List<Movie> movies = [];
  late Movie currentMovie;
  List<String> options = [];
  int score = 0;
  bool loading = true;
  final Random random = Random();

  @override
  void initState() {
    super.initState();
    loadGame();
  }

  Future loadGame() async {
    movies = await DatabaseHelper.instance.getMovies();
    nextQuestion();
    setState(() => loading = false);
  }

  void nextQuestion() {
    if (movies.isEmpty) return;
    if (movies.length < 4) return;

    currentMovie = movies[random.nextInt(movies.length)];

    List<String> allMovieNamesExceptCorrect = movies
        .map((m) => m.name)
        .toList();

    allMovieNamesExceptCorrect.remove(currentMovie.name);

    allMovieNamesExceptCorrect.shuffle(random);

    List<String> wrongOptions = allMovieNamesExceptCorrect.take(3).toList();

    options = [currentMovie.name, ...wrongOptions];

    options.shuffle(random);
  }

  void checkAnswer(BuildContext context, String answer) {
    if (answer == currentMovie.name) {

      // Çözüm: setState ile durum değişkenlerinin (score, currentMovie, options)
      // değiştiğini bildiriyoruz, bu da build metodunu yeniden çalıştırıyor.
      setState(() {
        score++;
        nextQuestion();
      });

    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (BuildContext context) =>
              ResultScreen(score: score),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Sessiz Sinema")),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text("Skor: $score", style: const TextStyle(fontSize: 22, color: Colors.white)),
          const SizedBox(height: 30),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(currentMovie.emoji1, style: const TextStyle(fontSize: 55)),
              const SizedBox(width: 15),
              Text(currentMovie.emoji2, style: const TextStyle(fontSize: 55)),
              const SizedBox(width: 15),
              Text(currentMovie.emoji3, style: const TextStyle(fontSize: 55)),
            ],
          ),
          const SizedBox(height: 40),

          for (var option in options)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(250, 50),
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 70)),
                onPressed: () => checkAnswer(context, option),
                child: Text(option, style: const TextStyle(fontSize: 18)),
              ),
            )
        ],
      ),
    );
  }
}

// ------------------------------------
// 4. Sonuç Ekranı (Stateless Widget)
// ------------------------------------
class ResultScreen extends StatelessWidget {
  final int score;

  const ResultScreen({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Oyun Bitti")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Skorun: $score", style: const TextStyle(fontSize: 30, color: Colors.white)),
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text("Tekrar Oyna"),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const GameScreen(),
                  ),
                );
              },
            )
          ],
        ),
      ),
    );
  }
}

// ------------------------------------
// 5. Ana Başlangıç Fonksiyonu
// ------------------------------------
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.grey[900],
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.blueGrey[800],
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueGrey[700],
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: const GameScreen(),
    ),
  );
}