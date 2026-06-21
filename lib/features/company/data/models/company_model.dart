import '../../domain/entities/company_entity.dart';

class CompanyModel extends CompanyEntity {
  const CompanyModel({
    required super.id,
    required super.name,
    super.logoUrl,
    super.coverUrl,
    super.industry,
    super.about,
    super.website,
    super.location,
    super.size,
    super.foundedYear,
    super.benefits,
    super.rating,
    super.reviewsCount,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json, String id) {
    return CompanyModel(
      id: id,
      name: json['name'] ?? '',
      logoUrl: json['logoUrl'] ?? '',
      coverUrl: json['coverUrl'] ?? '',
      industry: json['industry'] ?? '',
      about: json['about'] ?? '',
      website: json['website'] ?? '',
      location: json['location'] ?? '',
      size: json['size'] ?? '',
      foundedYear: json['foundedYear'] ?? 0,
      benefits: (json['benefits'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      reviewsCount: json['reviewsCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'logoUrl': logoUrl,
        'coverUrl': coverUrl,
        'industry': industry,
        'about': about,
        'website': website,
        'location': location,
        'size': size,
        'foundedYear': foundedYear,
        'benefits': benefits,
        'rating': rating,
        'reviewsCount': reviewsCount,
      };
}
