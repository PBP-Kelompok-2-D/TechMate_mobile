/// Model data untuk modul Troubleshooting.
/// Sumber data: /api/v1/troubleshooting/ (Django REST Framework).

/// Pilihan filter yang sama dengan `TroubleshootingArticle` di Django.
class TroubleshootingChoices {
  static const Map<String, String> devices = {
    'HP': 'Smartphone',
    'LAPTOP': 'Laptop',
    'TABLET': 'Tablet',
  };

  static const Map<String, String> categories = {
    'BATTERY': 'Baterai & Daya',
    'DISPLAY': 'Layar & Visual',
    'PERFORMANCE': 'Performa Lambat',
    'THERMAL': 'Overheating & Suhu',
    'HARDWARE': 'Komponen & Fisik',
  };
}

/// Format angka menjadi Rupiah, contoh: 150000 -> "Rp150.000".
String formatRupiah(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    buffer.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) buffer.write('.');
  }
  return 'Rp$buffer';
}

class ArticleFeedback {
  final int id;
  final String username;
  final bool isSolved;
  final int? actualRepairCost;
  final String comment;
  final DateTime createdAt;
  final bool isAuthor;

  ArticleFeedback({
    required this.id,
    required this.username,
    required this.isSolved,
    this.actualRepairCost,
    required this.comment,
    required this.createdAt,
    required this.isAuthor,
  });

  factory ArticleFeedback.fromJson(Map<String, dynamic> json) {
    return ArticleFeedback(
      id: json['id'] as int,
      username: json['username'] as String? ?? 'Anonim',
      isSolved: json['is_solved'] as bool? ?? false,
      actualRepairCost: json['actual_repair_cost'] as int?,
      comment: json['comment'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      isAuthor: json['is_author'] as bool? ?? false,
    );
  }
}

class ArticleStats {
  final int totalReviews;
  final int solvedCount;
  final int successRate;
  final int? avgActualCost;

  const ArticleStats({
    this.totalReviews = 0,
    this.solvedCount = 0,
    this.successRate = 0,
    this.avgActualCost,
  });

  factory ArticleStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ArticleStats();
    return ArticleStats(
      totalReviews: json['total_reviews'] as int? ?? 0,
      solvedCount: json['solved_count'] as int? ?? 0,
      successRate: json['success_rate'] as int? ?? 0,
      avgActualCost: json['avg_actual_cost'] as int?,
    );
  }
}

/// Satu artikel troubleshooting.
/// Endpoint daftar hanya mengirim field ringkas; field detail (gejala lengkap,
/// penyebab, solusi, feedback, dll.) terisi saat memanggil endpoint detail.
class TroubleshootingArticle {
  final int id;
  final String slug;
  final String title;
  final String deviceType;
  final String deviceTypeLabel;
  final String category;
  final String categoryLabel;
  final String recommendation;
  final String recommendationLabel;
  final String difficulty;
  final String difficultyLabel;
  final String symptomsPreview;
  final int estimatedCostMin;
  final int estimatedCostMax;
  final int helpfulCount;
  final bool isBookmarked;

  // Field detail
  final String symptoms;
  final String causes;
  final String stepByStepSolution;
  final String whenToReplace;
  final String relatedForumKeyword;
  final ArticleStats stats;
  final ArticleFeedback? userFeedback;
  final List<ArticleFeedback> feedbacks;

  TroubleshootingArticle({
    required this.id,
    required this.slug,
    required this.title,
    required this.deviceType,
    required this.deviceTypeLabel,
    required this.category,
    required this.categoryLabel,
    required this.recommendation,
    required this.recommendationLabel,
    required this.difficulty,
    required this.difficultyLabel,
    required this.symptomsPreview,
    required this.estimatedCostMin,
    required this.estimatedCostMax,
    required this.helpfulCount,
    required this.isBookmarked,
    this.symptoms = '',
    this.causes = '',
    this.stepByStepSolution = '',
    this.whenToReplace = '',
    this.relatedForumKeyword = '',
    this.stats = const ArticleStats(),
    this.userFeedback,
    this.feedbacks = const [],
  });

  /// Teks rentang biaya, contoh: "Rp150.000 - Rp350.000" atau "Gratis".
  String get costRangeLabel {
    if (estimatedCostMin == 0 && estimatedCostMax == 0) return 'Gratis (DIY)';
    if (estimatedCostMin == estimatedCostMax) {
      return formatRupiah(estimatedCostMin);
    }
    return '${formatRupiah(estimatedCostMin)} - ${formatRupiah(estimatedCostMax)}';
  }

  factory TroubleshootingArticle.fromJson(Map<String, dynamic> json) {
    final rawFeedbacks = json['feedbacks'] as List<dynamic>? ?? [];
    final rawUserFeedback = json['user_feedback'] as Map<String, dynamic>?;
    return TroubleshootingArticle(
      id: json['id'] as int,
      slug: json['slug'] as String,
      title: json['title'] as String? ?? '',
      deviceType: json['device_type'] as String? ?? 'ALL',
      deviceTypeLabel: json['device_type_label'] as String? ?? '',
      category: json['category'] as String? ?? '',
      categoryLabel: json['category_label'] as String? ?? '',
      recommendation: json['recommendation'] as String? ?? 'DIY',
      recommendationLabel: json['recommendation_label'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? 'EASY',
      difficultyLabel: json['difficulty_label'] as String? ?? '',
      symptomsPreview: json['symptoms_preview'] as String? ?? '',
      estimatedCostMin: json['estimated_cost_min'] as int? ?? 0,
      estimatedCostMax: json['estimated_cost_max'] as int? ?? 0,
      helpfulCount: json['helpful_count'] as int? ?? 0,
      isBookmarked: json['is_bookmarked'] as bool? ?? false,
      symptoms: json['symptoms'] as String? ?? '',
      causes: json['causes'] as String? ?? '',
      stepByStepSolution: json['step_by_step_solution'] as String? ?? '',
      whenToReplace: json['when_to_replace'] as String? ?? '',
      relatedForumKeyword: json['related_forum_keyword'] as String? ?? '',
      stats: ArticleStats.fromJson(json['stats'] as Map<String, dynamic>?),
      userFeedback: rawUserFeedback != null
          ? ArticleFeedback.fromJson(rawUserFeedback)
          : null,
      feedbacks: rawFeedbacks
          .map((e) => ArticleFeedback.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  TroubleshootingArticle copyWith({
    bool? isBookmarked,
    int? helpfulCount,
  }) {
    return TroubleshootingArticle(
      id: id,
      slug: slug,
      title: title,
      deviceType: deviceType,
      deviceTypeLabel: deviceTypeLabel,
      category: category,
      categoryLabel: categoryLabel,
      recommendation: recommendation,
      recommendationLabel: recommendationLabel,
      difficulty: difficulty,
      difficultyLabel: difficultyLabel,
      symptomsPreview: symptomsPreview,
      estimatedCostMin: estimatedCostMin,
      estimatedCostMax: estimatedCostMax,
      helpfulCount: helpfulCount ?? this.helpfulCount,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      symptoms: symptoms,
      causes: causes,
      stepByStepSolution: stepByStepSolution,
      whenToReplace: whenToReplace,
      relatedForumKeyword: relatedForumKeyword,
      stats: stats,
      userFeedback: userFeedback,
      feedbacks: feedbacks,
    );
  }
}
