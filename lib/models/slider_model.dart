
class SliderModel {
  final String id;
  final String courseId;
  final String imageUrl;

  SliderModel({
    required this.id,
    required this.courseId,
    required this.imageUrl,
  });

  factory SliderModel.fromMap(Map<String, dynamic> map, String id) {
    return SliderModel(
      id: id,
      courseId: map['courseId'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
    );
  }
}
