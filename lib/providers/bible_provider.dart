import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/bible.dart';

class BibleProvider with ChangeNotifier {
  Map<String, BibleBook> _books = {};
  bool _loaded = false;

  Map<String, BibleBook> get books => _books;
  bool get loaded => _loaded;

  BibleBook? getBook(String id) => _books[id];

  List<String> getChapter(String bookId, int chapter) {
    final book = _books[bookId];
    if (book == null) return [];
    return book.chapters[chapter.toString()] ?? [];
  }

  int getChapterCount(String bookId) {
    return _books[bookId]?.chapterCount ?? 0;
  }

  String getBookName(String bookId) {
    return _books[bookId]?.name ?? '알 수 없음';
  }

  String formatRef(String bookId, int chapter, {int? verse}) {
    final name = getBookName(bookId);
    if (verse != null) return '$name $chapter:$verse';
    return '$name $chapter장';
  }

  Future<void> loadBible() async {
    if (_loaded) return;
    try {
      final jsonStr = await rootBundle.loadString('assets/bible.json');
      final Map<String, dynamic> data = jsonDecode(jsonStr);
      
      _books = {};
      data.forEach((key, value) {
        final v = value as Map<String, dynamic>;
        final chaptersRaw = v['chapters'] as Map<String, dynamic>;
        final chapters = <String, List<String>>{};
        chaptersRaw.forEach((ck, cv) {
          chapters[ck] = List<String>.from(cv as List);
        });
        _books[key] = BibleBook(
          id: key,
          name: v['name'] as String,
          abbr: v['abbr'] as String,
          chapters: chapters,
        );
      });
      _loaded = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Bible load error: $e');
    }
  }
}
