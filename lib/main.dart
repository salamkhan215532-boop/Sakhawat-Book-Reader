import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SakhawatApp());
}

const Color darkGreen = Color(0xFF174D38);
const Color gold = Color(0xFFB58A32);
const Color cream = Color(0xFFFFF9EC);

class SakhawatApp extends StatelessWidget {
  const SakhawatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'د سخاوت او تجارت',
      theme: ThemeData(
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: darkGreen,
          primary: darkGreen,
        ),
        fontFamily: 'BahijTitr',
        appBarTheme: const AppBarTheme(
          backgroundColor: darkGreen,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class BookData {
  static List<dynamic> paragraphs = [];
  static List<dynamic> chapters = [];

  static Future<void> load() async {
    final String data =
        await rootBundle.loadString('assets/book/book_data.json');

    final Map<String, dynamic> decoded = jsonDecode(data);

    paragraphs = decoded['paragraphs'] ?? decoded['content'] ?? [];
    chapters = decoded['chapters'] ?? [];
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadBook();
  }

  Future<void> loadBook() async {
    try {
      await BookData.load();
      if (mounted) {
        setState(() => loading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'د کتاب فایل نه دی موندل شوی.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('د سخاوت او تجارت')),
        body: Center(child: Text(error!)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('د سخاوت او تجارت'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 25),
          const Icon(
            Icons.menu_book_rounded,
            size: 85,
            color: darkGreen,
          ),
          const SizedBox(height: 15),
          const Text(
            'د سخاوت او تجارت',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'د کتاب پېژندنه',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 21,
              color: gold,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'مصنف: مولانا محمد اسحاق ملاخیل\n'
            'نظرِ ثاني: مفتي رحیم الله احمدي\n'
            'ناشر: جامعه تعلیم الاسلام، مارکو، ننګرهار\n'
            'د اپلیکیشن ډیزاین: رحیم الله احمدي\n'
            'د اړیکې شمېره: 0775256211',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: TextStyle(fontSize: 17, height: 2),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: darkGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(16),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ChaptersPage(),
                ),
              );
            },
            icon: const Icon(Icons.menu_book),
            label: const Text(
              'د کتاب فهرست',
              style: TextStyle(fontSize: 20),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: darkGreen,
              padding: const EdgeInsets.all(15),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BookmarksPage(),
                ),
              );
            },
            icon: const Icon(Icons.bookmark),
            label: const Text('زما نښې'),
          ),
        ],
      ),
    );
  }
}

class ChaptersPage extends StatelessWidget {
  const ChaptersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final chapters = BookData.chapters;

    return Scaffold(
      appBar: AppBar(title: const Text('د کتاب فهرست')),
      body: chapters.isEmpty
          ? const Center(child: Text('د بابونو معلومات نشته.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: chapters.length,
              itemBuilder: (context, index) {
                final chapter = chapters[index];
                final title = chapter is Map
                    ? (chapter['title'] ?? chapter['name'] ?? '')
                        .toString()
                    : chapter.toString();

                return Card(
                  color: darkGreen,
                  margin: const EdgeInsets.symmetric(vertical: 7),
                  child: ListTile(
                    title: Text(
                      title,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_back_ios,
                      color: gold,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReadingPage(
                            chapterIndex: index,
                            chapterTitle: title,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

class ReadingPage extends StatefulWidget {
  final int chapterIndex;
  final String chapterTitle;

  const ReadingPage({
    super.key,
    required this.chapterIndex,
    required this.chapterTitle,
  });

  @override
  State<ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends State<ReadingPage> {
  final ValueNotifier<int> position = ValueNotifier<int>(0);

  List<dynamic> chapterParagraphs = [];

  @override
  void initState() {
    super.initState();
    loadChapter();
  }

  void loadChapter() {
    final chapter = BookData.chapters[widget.chapterIndex];

    if (chapter is Map && chapter['start'] != null) {
      final start = chapter['start'] as int;
      final end = chapter['end'] is int
          ? chapter['end'] as int
          : BookData.paragraphs.length;

      chapterParagraphs =
          BookData.paragraphs.sublist(start, end.clamp(start, BookData.paragraphs.length));
    } else {
      chapterParagraphs = BookData.paragraphs;
    }
  }

  Future<void> saveBookmark(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('bookmarks') ?? [];

    final item = jsonEncode({
      'chapter': widget.chapterTitle,
      'index': index,
      'text': chapterParagraphs[index]['text']?.toString() ?? '',
    });

    if (!saved.contains(item)) {
      saved.add(item);
      await prefs.setStringList('bookmarks', saved);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('نښه خوندي شوه')),
      );
    }
  }

  @override
  void dispose() {
    position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chapterTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: () => saveBookmark(position.value),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(18),
        itemCount: chapterParagraphs.length,
        itemBuilder: (context, index) {
          final item = chapterParagraphs[index];
          final text = item is Map
              ? (item['text'] ?? '').toString()
              : item.toString();

          return GestureDetector(
            onTap: () => position.value = index,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: Text(
                text,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.justify,
                style: const TextStyle(
                  fontSize: 18,
                  height: 2,
                  color: Colors.black87,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class BookmarksPage extends StatefulWidget {
  const BookmarksPage({super.key});

  @override
  State<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends State<BookmarksPage> {
  List<String> bookmarks = [];

  @override
  void initState() {
    super.initState();
    loadBookmarks();
  }

  Future<void> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      bookmarks = prefs.getStringList('bookmarks') ?? [];
    });
  }

  Future<void> deleteBookmark(int index) async {
    final prefs = await SharedPreferences.getInstance();
    bookmarks.removeAt(index);
    await prefs.setStringList('bookmarks', bookmarks);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('زما نښې')),
      body: bookmarks.isEmpty
          ? const Center(child: Text('تر اوسه کومه نښه نشته.'))
          : ListView.builder(
              itemCount: bookmarks.length,
              itemBuilder: (context, index) {
                final item = jsonDecode(bookmarks[index]);

                return Card(
                  child: ListTile(
                    title: Text(
                      item['chapter'] ?? '',
                      textDirection: TextDirection.rtl,
                    ),
                    subtitle: Text(
                      item['text'] ?? '',
                      maxLines: 2,
                      textDirection: TextDirection.rtl,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => deleteBookmark(index),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
