
import 'category_model.dart';

class InformationModel {
  final int id;
  final int categoryId;
  final String title;
  final String slug;
  final String? excerpt;
  final String content;
  final String? image;
  final DateTime? publishedAt;
  final String status;
  final CategoryModel? category;

  const InformationModel({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.slug,
    this.excerpt,
    required this.content,
    this.image,
    this.publishedAt,
    required this.status,
    this.category,
  });

  factory InformationModel.fromJson(Map<String, dynamic> json) {
    return InformationModel(
      id: (json['id'] as num).toInt(),
      categoryId: (json['category_id'] as num).toInt(),
      title: json['title']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      excerpt: json['excerpt']?.toString(),
      content: json['content']?.toString() ?? '',
      image: json['image']?.toString(),
      publishedAt: json['published_at'] != null
          ? DateTime.tryParse(json['published_at'].toString())
          : null,
      status: json['status']?.toString() ?? 'draft',
      category: json['category'] is Map<String, dynamic>
          ? CategoryModel.fromJson(
              json['category'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'title': title,
      'slug': slug,
      'excerpt': excerpt,
      'content': content,
      'image': image,
      'published_at': publishedAt?.toIso8601String(),
      'status': status,
      'category': category?.toJson(),
    };
  }
}
