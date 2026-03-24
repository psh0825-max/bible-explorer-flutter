class BibleBook {
  final String id;
  final String name;
  final String abbr;
  final Map<String, List<String>> chapters;

  BibleBook({
    required this.id,
    required this.name,
    required this.abbr,
    required this.chapters,
  });

  int get chapterCount => chapters.length;
}

// 구약 39권 + 신약 27권 = 66권
const List<String> otBooks = [
  '1','2','3','4','5','6','7','8','9','10',
  '11','12','13','14','15','16','17','18','19','20',
  '21','22','23','24','25','26','27','28','29','30',
  '31','32','33','34','35','36','37','38','39',
];

const List<String> ntBooks = [
  '40','41','42','43','44','45','46','47','48','49',
  '50','51','52','53','54','55','56','57','58','59',
  '60','61','62','63','64','65','66',
];
