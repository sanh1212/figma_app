// ==================== ANIMAL MODEL ====================
class Animal {
  final String id;
  final String name;
  final String scientificName;
  final String status; // 'Nguy cấp nghiêm trọng', 'Nguy cấp', 'Sắp nguy cấp', 'Ít lo ngại'
  final String genus;
  final String habitat;
  final String characteristics;
  final String threats;
  final String imagePath;
  final List<String> extraImages;

  const Animal({
    required this.id,
    required this.name,
    required this.scientificName,
    required this.status,
    required this.genus,
    required this.habitat,
    required this.characteristics,
    required this.threats,
    required this.imagePath,
    this.extraImages = const [],
  });
}

// ==================== NEWS MODEL ====================
class NewsItem {
  final String id;
  final String title;
  final String summary;
  final String content;
  final String imagePath;
  final String category; // 'Tin tức', 'Hoạt động', 'Mục tiêu', 'Khảo sát'
  final DateTime publishedAt;
  bool isFavorite;

  NewsItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.imagePath,
    required this.category,
    required this.publishedAt,
    this.isFavorite = false,
  });
}

// ==================== REPORT MODEL ====================
class ViolationReport {
  final String id;
  final String? userId;
  final String code; // RPT-001
  final String title;
  final String description;
  final String location;
  final String type; // 'Săn bắt trái phép', 'Buôn bán động vật', 'Phá hủy môi trường'
  final String severity; // 'Cao', 'Nghiêm trọng', 'Thấp'
  String status; // 'Mới', 'Đang xử lý', 'Đã giải quyết', 'Đã chuyển cơ quan', 'Không xác nhận'
  final int evidenceCount;
  final DateTime reportedAt;
  final List<String> evidenceImages;
  final String? imagePath;
  String? assignedTo;

  ViolationReport({
    required this.id,
    this.userId,
    required this.code,
    required this.title,
    required this.description,
    required this.location,
    required this.type,
    required this.severity,
    required this.status,
    required this.evidenceCount,
    required this.reportedAt,
    this.evidenceImages = const [],
    this.imagePath,
    this.assignedTo,
  });
}

// ==================== USER MODEL ====================
class AppUser {
  final String id;
  final String name;
  final String email;
  final String address;
  final String avatarPath;
  final int points;
  final int rank;
  final String role; // 'user', 'admin', 'moderator'
  final String mainRegion;
  final int reportCount;
  final int photoCount;
  final int articleCount;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.address,
    required this.avatarPath,
    required this.points,
    required this.rank,
    required this.role,
    required this.mainRegion,
    required this.reportCount,
    required this.photoCount,
    required this.articleCount,
  });

  AppUser copyWith({
    String? name,
    String? email,
    String? address,
    String? avatarPath,
    int? points,
    int? rank,
    String? role,
    String? mainRegion,
    int? reportCount,
    int? photoCount,
    int? articleCount,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      address: address ?? this.address,
      avatarPath: avatarPath ?? this.avatarPath,
      points: points ?? this.points,
      rank: rank ?? this.rank,
      role: role ?? this.role,
      mainRegion: mainRegion ?? this.mainRegion,
      reportCount: reportCount ?? this.reportCount,
      photoCount: photoCount ?? this.photoCount,
      articleCount: articleCount ?? this.articleCount,
    );
  }
}

// ==================== QUIZ MODEL ====================
class QuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final List<String> optionImages;

  const QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    this.optionImages = const [],
  });
}

// ==================== EVENT MODEL ====================
class VolunteerEvent {
  final String id;
  final String title;
  final String location;
  final DateTime startDate;
  final DateTime endDate;
  final String imagePath;
  bool isRegistered;

  VolunteerEvent({
    required this.id,
    required this.title,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.imagePath,
    this.isRegistered = false,
  });
}
