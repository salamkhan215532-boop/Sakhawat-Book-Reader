import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BookData.load();
  runApp(const SakhawatApp());
}

const Color darkGreen = Color(0xFF174D38);
const Color gold = Color(0xFFB58A32);
const Color cream = Color(0xFFFFF9EC);

class BookData {
  static List<Map<String, dynamic>> paragraphs = [];
  static List<Map<String, dynamic>> chapters = [];

  static Future<void> load() async {
    final data = await rootBundle.loadString(
      'assets/book/book_data.json',
    );

    final decoded = jsonDecode(data) as Map<String, dynamic>;

    paragraphs = (decoded['paragraphs'] as List)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    chapters = (decoded['chapters'] as List)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static int indexOfId(int id) {
    return paragraphs.indexWhere((p) => p['id'] == id);
  }

  static int chapterStart(int chapterIndex) {
    return indexOfId(
      chapters[chapterIndex]['paragraphId'] as int,
    );
  }

  static int chapterEnd(int chapterIndex) {
    if (chapterIndex + 1 < chapters.length) {
      return chapterStart(chapterIndex + 1);
    }
    return paragraphs.length;
  }

  static int chapterForParagraph(int paragraphIndex) {
    for (int i = chapters.length - 1; i >= 0; i--) {
      if (paragraphIndex >= chapterStart(i)) {
        return i;
      }
    }
    return 0;
  }

  static List<Map<String, dynamic>> getChapterParagraphs(
    int chapterIndex,
  ) {
    final start = chapterStart(chapterIndex);
    final end = chapterEnd(chapterIndex);

    if (start < 0 || start >= paragraphs.length) {
      return [];
    }

    return paragraphs.sublist(
      start,
      end.clamp(start, paragraphs.length),
    );
  }
}

class SakhawatApp extends StatelessWidget {
  const SakhawatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'د سخاوت فضیلت او برکت',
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

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int? savedChapter;
  double savedOffset = 0;

  @override
  void initState() {
    super.initState();
    loadLastPosition();
  }

  Future<void> loadLastPosition() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      savedChapter = prefs.getInt('lastChapter');
      savedOffset = prefs.getDouble('lastOffset') ?? 0;
    });
  }

  void openReader(int chapter) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReadingPage(
          chapterIndex: chapter,
        ),
      ),
    ).then((_) => loadLastPosition());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('د سخاوت فضیلت او برکت'),
        actions: [
          IconButton(
            tooltip: 'په کتاب کې لټون',
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SearchPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/book/cover.png',
              height: 260,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.menu_book_rounded,
                size: 110,
                color: darkGreen,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'د سخاوت فضیلت او برکت',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'د کتاب پېژندنه',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 21,
              color: gold,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'مصنف: مولانا محمد اسحاق ملاخیل\n'
            'نظرِ ثاني: مفتي رحیم الله احمدي\n'
            'ناشر: جامعه تعلیم الاسلام، مارکو، ننګرهار\n'
            'د اپلیکیشن ډیزاین: رحیم الله احمدي\n'
            'د اړیکې شمېره: 0775256211',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: TextStyle(fontSize: 16, height: 2),
          ),
          const SizedBox(height: 25),

          if (savedChapter != null &&
              savedChapter! >= 0 &&
              savedChapter! < BookData.chapters.length)
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
              ),
              onPressed: () => openReader(savedChapter!),
              icon: const Icon(Icons.play_arrow),
              label: const Text(
                'له خپل وروستي ځای څخه لوستل',
                style: TextStyle(fontSize: 18),
              ),
            ),

          const SizedBox(height: 12),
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
              ).then((_) => loadLastPosition());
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
                  builder: (_) => const SearchPage(),
                ),
              );
            },
            icon: const Icon(Icons.search),
            label: const Text('په کتاب کې لټون'),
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
    return Scaffold(
      appBar: AppBar(title: const Text('د کتاب فهرست')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: BookData.chapters.length,
        itemBuilder: (context, index) {
          final title = BookData.chapters[index]['title'].toString();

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
  final double initialOffset;

  const ReadingPage({
    super.key,
    required this.chapterIndex,
    this.initialOffset = 0,
  });

  @override
  State<ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends State<ReadingPage> {
  late final ScrollController controller;
  late final List<Map<String, dynamic>> items;

  Timer? saveTimer;

  bool askingResume = false;

  @override
  void initState() {
    super.initState();

    items = BookData.getChapterParagraphs(
      widget.chapterIndex,
    );

    controller = ScrollController(
      initialScrollOffset: widget.initialOffset,
    );

    controller.addListener(onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      askResumeIfNeeded();
    });
  }

  Future<void> askResumeIfNeeded() async {
    if (!mounted || askingResume || widget.initialOffset > 0) {
      return;
    }

    askingResume = true;

    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    final chapter = prefs.getInt('lastChapter');
    final offset = prefs.getDouble('lastOffset') ?? 0;

    if (chapter == widget.chapterIndex && offset > 0) {
      final answer = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text(
            'د مطالعې دوام',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
          ),
          content: const Text(
            'تاسو مخکې له کوم ځایه مطالعه پرېښې وه، '
            'هماغلته یې پیل کړئ؟',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: TextStyle(fontSize: 17, height: 1.8),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: darkGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('هو، هماغلته پیل کړئ'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('نه، له سره پیل کړئ'),
            ),
          ],
        ),
      );

      if (!mounted) return;

      if (answer == true && controller.hasClients) {
        final target = offset.clamp(
          0.0,
          controller.position.maxScrollExtent,
        );

        controller.jumpTo(target);
      }
    }

    savePosition();
  }

  void onScroll() {
    saveTimer?.cancel();

    saveTimer = Timer(
      const Duration(milliseconds: 700),
      savePosition,
    );
  }

  Future<void> savePosition() async {
    if (!controller.hasClients) return;

    final chapter = widget.chapterIndex;
    final offset = controller.offset;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('lastChapter', chapter);
    await prefs.setDouble('lastOffset', offset);
  }

  Future<void> addBookmark() async {
    final nameController = TextEditingController();

    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('د نښې نوم'),
        content: TextField(
          controller: nameController,
          textDirection: TextDirection.rtl,
          decoration: const InputDecoration(
            hintText: 'د نښې نوم ولیکئ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('لغوه'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(
                context,
                nameController.text.trim(),
              );
            },
            child: const Text('خوندي کول'),
          ),
        ],
      ),
    );

    nameController.dispose();

    if (name == null || name.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('bookmarks') ?? [];

    final bookmark = {
      'name': name,
      'chapter': widget.chapterIndex,
      'offset': controller.hasClients
          ? controller.offset
          : 0.0,
    };

    saved.add(jsonEncode(bookmark));

    await prefs.setStringList('bookmarks', saved);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('نښه خوندي شوه'),
      ),
    );
  }

  void openChapterSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SearchPage(
          initialChapter: widget.chapterIndex,
        ),
      ),
    );
  }

  @override
  void dispose() {
    saveTimer?.cancel();

    if (controller.hasClients) {
      final offset = controller.offset;
      final chapter = widget.chapterIndex;

      SharedPreferences.getInstance().then((prefs) async {
        await prefs.setInt('lastChapter', chapter);
        await prefs.setDouble('lastOffset', offset);
      });
    }

    controller.removeListener(onScroll);
    controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = BookData.chapters[
      widget.chapterIndex
    ]['title'].toString();

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'په دې باب کې لټون',
            icon: const Icon(Icons.search),
            onPressed: openChapterSearch,
          ),
          IconButton(
            tooltip: 'نښه خوندي کول',
            icon: const Icon(Icons.bookmark_add),
            onPressed: addBookmark,
          ),
        ],
      ),
      body: items.isEmpty
          ? const Center(
              child: Text('د دې باب متن نشته.'),
            )
          : ListView.builder(
              controller: controller,
              padding: const EdgeInsets.all(18),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];

                final text = item['text']?.toString() ?? '';

                final isHeading =
                    item['alignment'] == 'center' ||
                    item['isChapter'] == true;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    text,
                    textDirection: TextDirection.rtl,
                    textAlign: isHeading
                        ? TextAlign.center
                        : TextAlign.justify,
                    style: TextStyle(
                      fontSize: isHeading ? 20 : 18,
                      height: 2,
                      fontWeight: isHeading
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isHeading
                          ? darkGreen
                          : Colors.black87,
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class SearchPage extends StatefulWidget {
  final int? initialChapter;

  const SearchPage({
    super.key,
    this.initialChapter,
  });

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController searchController =
      TextEditingController();

  int? selectedChapter;

  List<int> results = [];

  @override
  void initState() {
    super.initState();
    selectedChapter = widget.initialChapter;
  }

  void search(String query) {
    final q = query.trim().toLowerCase();

    if (q.isEmpty) {
      setState(() => results = []);
      return;
    }

    final found = <int>[];

    for (int i = 0; i < BookData.paragraphs.length; i++) {
      final paragraph = BookData.paragraphs[i];

      final text = paragraph['text']
          ?.toString()
          .toLowerCase() ?? '';

      if (selectedChapter != null) {
        final start = BookData.chapterStart(selectedChapter!);
        final end = BookData.chapterEnd(selectedChapter!);

        if (i < start || i >= end) continue;
      }

      if (text.contains(q)) {
        found.add(i);
      }
    }

    setState(() => results = found);
  }

  void openResult(int paragraphIndex) {
    final chapter = BookData.chapterForParagraph(
      paragraphIndex,
    );

    final start = BookData.chapterStart(chapter);
    final localIndex = paragraphIndex - start;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReadingPage(
          chapterIndex: chapter,
          initialOffset: localIndex * 180.0,
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('په کتاب کې لټون'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              textDirection: TextDirection.rtl,
              onChanged: search,
              decoration: InputDecoration(
                hintText: 'کلمه یا جمله ولیکئ...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
            ),
            child: DropdownButtonFormField<int?>(
              value: selectedChapter,
              decoration: const InputDecoration(
                labelText: 'د لټون ځای',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('ټول کتاب'),
                ),
                ...List.generate(
                  BookData.chapters.length,
                  (i) => DropdownMenuItem<int?>(
                    value: i,
                    child: Text(
                      BookData.chapters[i]['title'].toString(),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedChapter = value;
                });

                search(searchController.text);
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: results.isEmpty
                ? const Center(
                    child: Text(
                      'د لټون پایلې به دلته ښکاره شي.',
                    ),
                  )
                : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final paragraphIndex = results[index];

                      final paragraph =
                          BookData.paragraphs[paragraphIndex];

                      final chapterIndex =
                          BookData.chapterForParagraph(
                        paragraphIndex,
                      );

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: ListTile(
                          title: Text(
                            BookData.chapters[chapterIndex]
                                ['title']
                                .toString(),
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              color: darkGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            paragraph['text'].toString(),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.rtl,
                          ),
                          trailing: const Icon(
                            Icons.arrow_back_ios,
                            color: gold,
                          ),
                          onTap: () => openResult(
                            paragraphIndex,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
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

    if (!mounted) return;

    setState(() {
      bookmarks = prefs.getStringList('bookmarks') ?? [];
    });
  }

  Future<void> deleteBookmark(int index) async {
    final prefs = await SharedPreferences.getInstance();

    bookmarks.removeAt(index);

    await prefs.setStringList(
      'bookmarks',
      bookmarks,
    );

    setState(() {});
  }

  Future<void> renameBookmark(int index) async {
    final item = Map<String, dynamic>.from(
      jsonDecode(bookmarks[index]),
    );

    final controller = TextEditingController(
      text: item['name']?.toString() ?? '',
    );

    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('د نښې نوم بدلول'),
        content: TextField(
          controller: controller,
          textDirection: TextDirection.rtl,
          decoration: const InputDecoration(
            hintText: 'نوی نوم ولیکئ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('لغوه'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(
                context,
                controller.text.trim(),
              );
            },
            child: const Text('بدلول'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (newName == null || newName.isEmpty) return;

    item['name'] = newName;
    bookmarks[index] = jsonEncode(item);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      'bookmarks',
      bookmarks,
    );

    setState(() {});
  }

  void openBookmark(int index) {
    final item = Map<String, dynamic>.from(
      jsonDecode(bookmarks[index]),
    );

    final chapter = item['chapter'] as int;
    final offset = (item['offset'] as num).toDouble();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReadingPage(
          chapterIndex: chapter,
          initialOffset: offset,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('زما نښې'),
      ),
      body: bookmarks.isEmpty
          ? const Center(
              child: Text('تر اوسه کومه نښه نشته.'),
            )
          : ListView.builder(
              itemCount: bookmarks.length,
              itemBuilder: (context, index) {
                final item = Map<String, dynamic>.from(
                  jsonDecode(bookmarks[index]),
                );

                final chapter = item['chapter'] as int;

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: ListTile(
                    onTap: () => openBookmark(index),
                    title: Text(
                      item['name']?.toString() ?? '',
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: darkGreen,
                      ),
                    ),
                    subtitle: Text(
                      BookData.chapters[chapter]['title'].toString(),
                      textDirection: TextDirection.rtl,
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'rename') {
                          renameBookmark(index);
                        } else if (value == 'delete') {
                          deleteBookmark(index);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'rename',
                          child: Text('نوم بدلول'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('حذف کول'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
