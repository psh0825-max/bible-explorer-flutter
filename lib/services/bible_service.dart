import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/models.dart';

class BibleService {
  static Map<String, BibleBook>? _bible;
  static Map<String, ChapterQuiz>? _quizzes;

  static Future<void> init() async {
    if (_bible != null) return;

    final bibleJson = await rootBundle.loadString('assets/bible.json');
    final quizJson =
        await rootBundle.loadString('assets/chapter-quizzes.json');

    final bibleData = jsonDecode(bibleJson) as Map<String, dynamic>;
    final quizData = jsonDecode(quizJson) as Map<String, dynamic>;

    _bible = {};
    for (final entry in bibleData.entries) {
      final bookData = entry.value as Map<String, dynamic>;
      final chapters = <String, List<String>>{};
      final chaptersData = bookData['chapters'] as Map<String, dynamic>;
      for (final ch in chaptersData.entries) {
        chapters[ch.key] =
            List<String>.from(ch.value as List);
      }
      _bible![entry.key] = BibleBook(
        num: entry.key,
        name: bookData['name'] as String,
        abbr: bookData['abbr'] as String,
        chapters: chapters,
      );
    }

    _quizzes = {};
    for (final entry in quizData.entries) {
      _quizzes![entry.key] =
          ChapterQuiz.fromJson(entry.value as Map<String, dynamic>);
    }
  }

  static Map<String, BibleBook> get bible {
    assert(_bible != null, 'BibleService not initialized');
    return _bible!;
  }

  static BibleBook? getBook(String bookNum) => _bible?[bookNum];

  static List<String> getChapter(String bookNum, int chapter) =>
      _bible?[bookNum]?.getChapter(chapter) ?? [];

  static int getChapterCount(String bookNum) =>
      _bible?[bookNum]?.chapterCount ?? 0;

  static ChapterQuiz? getChapterQuiz(String bookNum, int chapter) =>
      _quizzes?['$bookNum-$chapter'];

  static List<BibleBook> get allBooks {
    final books = _bible?.values.toList() ?? [];
    books.sort((a, b) => int.parse(a.num).compareTo(int.parse(b.num)));
    return books;
  }

  static List<BibleBook> get otBooks {
    return allBooks.where((b) => int.parse(b.num) <= 39).toList();
  }

  static List<BibleBook> get ntBooks {
    return allBooks.where((b) => int.parse(b.num) >= 40).toList();
  }

  static String formatRef(String bookNum, int chapter, [int? verse]) {
    final book = getBook(bookNum);
    if (book == null) return '';
    if (verse != null) return '${book.abbr} $chapter:$verse';
    return '${book.name} $chapter장';
  }
}
