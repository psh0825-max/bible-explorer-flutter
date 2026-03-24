const String kBaseUrl =
    'https://bible-explorer-1047636559780.asia-northeast3.run.app';

const List<Map<String, dynamic>> kBookCategories = [
  {
    'name': '모세오경',
    'books': ['1', '2', '3', '4', '5'],
    'color': 0xFFD97706,
  },
  {
    'name': '역사서',
    'books': ['6', '7', '8', '9', '10', '11', '12', '13', '14', '15', '16', '17'],
    'color': 0xFF059669,
  },
  {
    'name': '시가서',
    'books': ['18', '19', '20', '21', '22'],
    'color': 0xFF7C3AED,
  },
  {
    'name': '대선지서',
    'books': ['23', '24', '25', '26', '27'],
    'color': 0xFFDC2626,
  },
  {
    'name': '소선지서',
    'books': ['28', '29', '30', '31', '32', '33', '34', '35', '36', '37', '38', '39'],
    'color': 0xFFDB2777,
  },
  {
    'name': '복음서',
    'books': ['40', '41', '42', '43'],
    'color': 0xFF2563EB,
  },
  {
    'name': '역사서(신약)',
    'books': ['44'],
    'color': 0xFF0891B2,
  },
  {
    'name': '바울서신',
    'books': ['45', '46', '47', '48', '49', '50', '51', '52', '53', '54', '55', '56', '57'],
    'color': 0xFF16A34A,
  },
  {
    'name': '일반서신/예언서',
    'books': ['58', '59', '60', '61', '62', '63', '64', '65', '66'],
    'color': 0xFFEA580C,
  },
];

const List<Map<String, dynamic>> kBadges = [
  {'id': 'first_read', 'name': '첫 탐험', 'desc': '첫 장을 읽었습니다', 'icon': '📖'},
  {'id': 'read_10', 'name': '열정 탐험가', 'desc': '10장 읽기 완료', 'icon': '🔥'},
  {'id': 'read_50', 'name': '성경 탐험가', 'desc': '50장 읽기 완료', 'icon': '⭐'},
  {'id': 'read_100', 'name': '말씀 수호자', 'desc': '100장 읽기 완료', 'icon': '🛡️'},
  {'id': 'first_quiz', 'name': '퀴즈 도전자', 'desc': '첫 퀴즈 완료', 'icon': '🎯'},
  {'id': 'quiz_perfect', 'name': '완벽한 지식', 'desc': '퀴즈 만점 달성', 'icon': '💎'},
  {'id': 'first_memo', 'name': '암송 시작', 'desc': '첫 구절 암송', 'icon': '📝'},
  {'id': 'memo_10', 'name': '말씀 암송가', 'desc': '10구절 암송 완료', 'icon': '🎵'},
  {'id': 'streak_7', 'name': '7일 연속', 'desc': '7일 연속 학습', 'icon': '🌟'},
  {'id': 'streak_30', 'name': '한 달 연속', 'desc': '30일 연속 학습', 'icon': '🏆'},
  {'id': 'points_100', 'name': '탐험 100점', 'desc': '100 XP 달성', 'icon': '💰'},
  {'id': 'points_500', 'name': '탐험 500점', 'desc': '500 XP 달성', 'icon': '💫'},
  {'id': 'points_1000', 'name': '탐험 1000점', 'desc': '1000 XP 달성', 'icon': '🌙'},
  {'id': 'ot_complete', 'name': '구약 완독', 'desc': '구약성경 완독', 'icon': '📜'},
  {'id': 'nt_complete', 'name': '신약 완독', 'desc': '신약성경 완독', 'icon': '✝️'},
];

const List<Map<String, dynamic>> kLevelTitles = [
  {'min': 1, 'max': 5, 'title': '새싹 탐험가', 'color': 0xFF6B7280},
  {'min': 6, 'max': 10, 'title': '초보 탐험가', 'color': 0xFF10B981},
  {'min': 11, 'max': 15, 'title': '모험 탐험가', 'color': 0xFF3B82F6},
  {'min': 16, 'max': 20, 'title': '용맹 탐험가', 'color': 0xFF8B5CF6},
  {'min': 21, 'max': 25, 'title': '영웅 탐험가', 'color': 0xFFF59E0B},
  {'min': 26, 'max': 30, 'title': '전설 탐험가', 'color': 0xFFEF4444},
  {'min': 31, 'max': 40, 'title': '성경 마스터', 'color': 0xFFEC4899},
  {'min': 41, 'max': 50, 'title': '말씀의 수호자', 'color': 0xFFFFD700},
];

int getLevelFromXp(int xp) {
  if (xp < 100) return 1;
  if (xp < 250) return 2;
  if (xp < 500) return 3;
  if (xp < 900) return 4;
  if (xp < 1400) return 5;
  if (xp < 2000) return 6;
  if (xp < 2700) return 7;
  if (xp < 3500) return 8;
  if (xp < 4400) return 9;
  if (xp < 5400) return 10;
  final level = 10 + ((xp - 5400) ~/ 1000) + 1;
  return level.clamp(1, 50);
}

String getLevelTitle(int level) {
  for (final t in kLevelTitles) {
    if (level >= (t['min'] as int) && level <= (t['max'] as int)) {
      return t['title'] as String;
    }
  }
  return '말씀의 수호자';
}

int getXpForNextLevel(int xp) {
  const thresholds = [
    100, 250, 500, 900, 1400, 2000, 2700, 3500, 4400, 5400
  ];
  for (final t in thresholds) {
    if (xp < t) return t;
  }
  final level = getLevelFromXp(xp);
  return 5400 + (level - 9) * 1000;
}
