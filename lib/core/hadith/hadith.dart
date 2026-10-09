/// Satu hadist: teks Arab berharakat, terjemahan, sumber kitab, dan derajat.
class Hadith {
  const Hadith({
    required this.id,
    required this.arabic,
    required this.translation,
    required this.source,
    required this.grade,
  });

  final int id;
  final String arabic;
  final String translation;
  final String source;
  final String grade;

  factory Hadith.fromJson(Map<String, dynamic> json) => Hadith(
    id: json['id'] as int,
    arabic: json['arabic'] as String,
    translation: json['translation'] as String,
    source: json['source'] as String,
    grade: json['grade'] as String,
  );
}
