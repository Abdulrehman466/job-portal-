import 'package:equatable/equatable.dart';

class CompanyEntity extends Equatable {
  final String id;
  final String name;
  final String logoUrl;
  final String coverUrl;
  final String industry;
  final String about;
  final String website;
  final String location;
  final String size; // e.g. "51-200 employees"
  final int foundedYear;
  final List<String> benefits;
  final double rating;
  final int reviewsCount;

  const CompanyEntity({
    required this.id,
    required this.name,
    this.logoUrl = '',
    this.coverUrl = '',
    this.industry = '',
    this.about = '',
    this.website = '',
    this.location = '',
    this.size = '',
    this.foundedYear = 0,
    this.benefits = const [],
    this.rating = 0,
    this.reviewsCount = 0,
  });

  @override
  List<Object?> get props => [id, name];
}
