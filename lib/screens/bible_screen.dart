import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../models/bible.dart';
import '../providers/bible_provider.dart';
import '../providers/stats_provider.dart';
import '../services/local_storage.dart';

class BibleScreen extends StatelessWidget {
  const BibleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('성경', style: TextStyle(fontWeight: FontWeight.bold)),
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textTertiary,
            tabs: const [
              Tab(text: '구약 (39)'),
              Tab(text: '신약 (27)'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _BookList(bookIds: otBooks),
            _BookList(bookIds: ntBooks),
          ],
        ),
      ),
    );
  }
}

class _BookList extends StatelessWidget {
  final List<String> bookIds;
  const _BookList({required this.bookIds});

  @override
  Widget build(BuildContext context) {
    final bible = context.watch<BibleProvider>();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookIds.length,
      itemBuilder: (context, i) {
        final id = bookIds[i];
        final book = bible.getBook(id);
        if (book == null) return const SizedBox.shrink();

        final readCount = LocalStorage.getReadingProgress()
            .where((r) => r['book'] == id)
            .length;

        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => _ChapterListScreen(bookId: id)),
          ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(id, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(book.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('${book.chapterCount}장', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                if (readCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('$readCount장', style: const TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.bold)),
                  ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ChapterListScreen extends StatelessWidget {
  final String bookId;
  const _ChapterListScreen({required this.bookId});

  @override
  Widget build(BuildContext context) {
    final bible = context.watch<BibleProvider>();
    final chapterCount = bible.getChapterCount(bookId);
    final bookName = bible.getBookName(bookId);

    return Scaffold(
      appBar: AppBar(title: Text(bookName, style: const TextStyle(fontWeight: FontWeight.bold))),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: chapterCount,
        itemBuilder: (context, i) {
          final chapter = i + 1;
          final isRead = LocalStorage.isChapterRead(bookId, chapter);

          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => _ReadingScreen(bookId: bookId, chapter: chapter)),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: isRead ? AppColors.success.withValues(alpha: 0.2) : AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: isRead ? Border.all(color: AppColors.success.withValues(alpha: 0.4)) : null,
              ),
              child: Center(
                child: Text(
                  '$chapter',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isRead ? AppColors.success : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ReadingScreen extends StatelessWidget {
  final String bookId;
  final int chapter;
  const _ReadingScreen({required this.bookId, required this.chapter});

  @override
  Widget build(BuildContext context) {
    final bible = context.read<BibleProvider>();
    final stats = context.read<StatsProvider>();
    final verses = bible.getChapter(bookId, chapter);
    final title = bible.formatRef(bookId, chapter);

    return Scaffold(
      appBar: AppBar(title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
      body: verses.isEmpty
          ? const Center(child: Text('내용을 불러올 수 없습니다'))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: verses.length + 1, // +1 for complete button
              itemBuilder: (context, i) {
                if (i == verses.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await stats.markRead(bookId, chapter);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('$title 읽기 완료! +10 포인트 🎉'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                          Navigator.pop(context);
                        }
                      },
                      icon: const Icon(Icons.check_circle),
                      label: const Text('읽기 완료', style: TextStyle(fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 32,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          verses[i],
                          style: const TextStyle(fontSize: 16, height: 1.7, color: AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
