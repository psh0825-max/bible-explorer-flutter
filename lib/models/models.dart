class UserSession {
  final String id;
  final String name;
  final String role;
  final String? classId;
  final String? classCode;
  final String? className;
  final String? email;
  final String? churchName;

  const UserSession({
    required this.id,
    required this.name,
    required this.role,
    this.classId,
    this.classCode,
    this.className,
    this.email,
    this.churchName,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) => UserSession(
        id: json['id'] as String,
        name: json['name'] as String,
        role: json['role'] as String,
        classId: json['classId'] as String?,
        classCode: json['classCode'] as String?,
        className: json['className'] as String?,
        email: json['email'] as String?,
        churchName: json['churchName'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        if (classId != null) 'classId': classId,
        if (classCode != null) 'classCode': classCode,
        if (className != null) 'className': className,
        if (email != null) 'email': email,
        if (churchName != null) 'churchName': churchName,
      };
}

class BibleBook {
  final String num;
  final String name;
  final String abbr;
  final Map<String, List<String>> chapters;

  const BibleBook({
    required this.num,
    required this.name,
    required this.abbr,
    required this.chapters,
  });

  int get chapterCount => chapters.length;

  List<String> getChapter(int chapter) =>
      chapters[chapter.toString()] ?? [];
}

class ChapterQuiz {
  final int book;
  final int chapter;
  final String bookName;
  final String reference;
  final String question;
  final List<String> options;
  final int answer;
  final String explanation;

  const ChapterQuiz({
    required this.book,
    required this.chapter,
    required this.bookName,
    required this.reference,
    required this.question,
    required this.options,
    required this.answer,
    required this.explanation,
  });

  factory ChapterQuiz.fromJson(Map<String, dynamic> json) => ChapterQuiz(
        book: json['book'] as int,
        chapter: json['chapter'] as int,
        bookName: json['bookName'] as String,
        reference: json['reference'] as String,
        question: json['question'] as String,
        options: List<String>.from(json['options'] as List),
        answer: json['answer'] as int,
        explanation: json['explanation'] as String? ?? '',
      );
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int answer;
  final String? explanation;

  const QuizQuestion({
    required this.question,
    required this.options,
    required this.answer,
    this.explanation,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
        question: json['question'] as String,
        options: List<String>.from(json['options'] as List),
        answer: json['answer'] as int,
        explanation: json['explanation'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'question': question,
        'options': options,
        'answer': answer,
        if (explanation != null) 'explanation': explanation,
      };
}

class Quiz {
  final String id;
  final String classId;
  final String teacherId;
  final String title;
  final List<QuizQuestion> questions;
  final DateTime createdAt;

  const Quiz({
    required this.id,
    required this.classId,
    required this.teacherId,
    required this.title,
    required this.questions,
    required this.createdAt,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) => Quiz(
        id: json['id'] as String,
        classId: json['class_id'] as String? ?? '',
        teacherId: json['teacher_id'] as String? ?? '',
        title: json['title'] as String,
        questions: (json['questions'] as List? ?? [])
            .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
            .toList(),
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );
}

class QuizResult {
  final String quizId;
  final int score;
  final int total;
  final DateTime completedAt;

  const QuizResult({
    required this.quizId,
    required this.score,
    required this.total,
    required this.completedAt,
  });
}

class Assignment {
  final String id;
  final String classId;
  final String type;
  final Map<String, dynamic> content;
  final String? dueDate;
  final DateTime createdAt;
  bool completed;

  Assignment({
    required this.id,
    required this.classId,
    required this.type,
    required this.content,
    this.dueDate,
    required this.createdAt,
    this.completed = false,
  });

  factory Assignment.fromJson(Map<String, dynamic> json) => Assignment(
        id: json['id'] as String,
        classId: json['class_id'] as String? ?? '',
        type: json['type'] as String,
        content: Map<String, dynamic>.from(
            json['content'] as Map? ?? {}),
        dueDate: json['due_date'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
            : DateTime.now(),
        completed: json['completed'] as bool? ?? false,
      );
}

class Announcement {
  final String id;
  final String classId;
  final String message;
  final DateTime createdAt;

  const Announcement({
    required this.id,
    required this.classId,
    required this.message,
    required this.createdAt,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) => Announcement(
        id: json['id'] as String,
        classId: json['class_id'] as String? ?? '',
        message: json['message'] as String,
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );
}

class Material {
  final String id;
  final String title;
  final String fileUrl;
  final String type;
  final DateTime createdAt;

  const Material({
    required this.id,
    required this.title,
    required this.fileUrl,
    required this.type,
    required this.createdAt,
  });

  factory Material.fromJson(Map<String, dynamic> json) => Material(
        id: json['id'] as String,
        title: json['title'] as String,
        fileUrl: json['file_url'] as String,
        type: json['type'] as String? ?? '',
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );
}

class StudentDashboard {
  final int totalPoints;
  final int level;
  final String levelTitle;
  final int chaptersRead;
  final int quizzesTaken;
  final int memorizedVerses;
  final int currentStreak;
  final int badgeCount;
  final List<Map<String, dynamic>> recentActivity;

  const StudentDashboard({
    required this.totalPoints,
    required this.level,
    required this.levelTitle,
    required this.chaptersRead,
    required this.quizzesTaken,
    required this.memorizedVerses,
    required this.currentStreak,
    required this.badgeCount,
    required this.recentActivity,
  });
}

class LeaderboardEntry {
  final String userId;
  final String name;
  final int totalPoints;
  final int level;
  final int rank;

  const LeaderboardEntry({
    required this.userId,
    required this.name,
    required this.totalPoints,
    required this.level,
    required this.rank,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json, int rank) =>
      LeaderboardEntry(
        userId: json['user_id'] as String? ?? json['id'] as String? ?? '',
        name: json['name'] as String? ?? '알 수 없음',
        totalPoints: json['total_points'] as int? ?? 0,
        level: json['level'] as int? ?? 1,
        rank: rank,
      );
}

class ChatMessage {
  final String role; // 'user' or 'assistant'
  final String content;
  final DateTime timestamp;

  const ChatMessage({
    required this.role,
    required this.content,
    required this.timestamp,
  });
}

class BibleCharacterCard {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final String rarity;
  final int points;
  bool collected;

  BibleCharacterCard({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    required this.rarity,
    required this.points,
    this.collected = false,
  });
}

class ReadingPlan {
  final String id;
  final String name;
  final String description;
  final List<String> schedule;
  int currentDay;
  bool completed;

  ReadingPlan({
    required this.id,
    required this.name,
    required this.description,
    required this.schedule,
    this.currentDay = 0,
    this.completed = false,
  });
}

class ClassInfo {
  final String id;
  final String name;
  final String inviteCode;
  final String teacherId;
  final String? churchName;

  const ClassInfo({
    required this.id,
    required this.name,
    required this.inviteCode,
    required this.teacherId,
    this.churchName,
  });

  factory ClassInfo.fromJson(Map<String, dynamic> json) => ClassInfo(
        id: json['id'] as String,
        name: json['name'] as String,
        inviteCode: json['invite_code'] as String,
        teacherId: json['teacher_id'] as String,
        churchName: json['church_name'] as String?,
      );
}

class Student {
  final String id;
  final String name;
  final int totalPoints;
  final int level;
  final int chaptersRead;

  const Student({
    required this.id,
    required this.name,
    required this.totalPoints,
    required this.level,
    required this.chaptersRead,
  });

  factory Student.fromJson(Map<String, dynamic> json) => Student(
        id: json['id'] as String,
        name: json['name'] as String,
        totalPoints: json['total_points'] as int? ?? 0,
        level: json['level'] as int? ?? 1,
        chaptersRead: json['chapters_read'] as int? ?? 0,
      );
}
