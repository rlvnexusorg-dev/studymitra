class CourseModel {
  final String id;
  final String title;
  final String description;
  final String thumbnail;
  final String category;
  final String instructorName;
  final bool isFree;
  final double price;
  final List<String> enrolledUsers;
  final DateTime createdAt;

  CourseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnail,
    required this.category,
    required this.instructorName,
    required this.isFree,
    required this.price,
    required this.enrolledUsers,
    required this.createdAt,
  });

  // Firestore se data lene ke liye
  factory CourseModel.fromMap(Map<String, dynamic> map, String id) {
    return CourseModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      thumbnail: map['thumbnail'] ?? '',
      category: map['category'] ?? '',
      instructorName: map['instructorName'] ?? '',
      isFree: map['isFree'] ?? true,
      price: (map['price'] ?? 0).toDouble(),
      enrolledUsers: List<String>.from(map['enrolledUsers'] ?? []),
      createdAt: map['createdAt']?.toDate() ?? DateTime.now(),
    );
  }

  // Firestore mein save karne ke liye
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'thumbnail': thumbnail,
      'category': category,
      'instructorName': instructorName,
      'isFree': isFree,
      'price': price,
      'enrolledUsers': enrolledUsers,
      'createdAt': createdAt,
    };
  }
}