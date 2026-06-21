import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/company_model.dart';
import '../../domain/entities/company_entity.dart';

final companyByIdProvider = FutureProvider.family<CompanyEntity?, String>((ref, companyId) async {
  final firestore = ref.watch(firestoreProvider);
  final doc = await firestore.collection(AppConstants.companiesCollection).doc(companyId).get();
  if (!doc.exists) return null;
  return CompanyModel.fromJson(doc.data()!, doc.id);
});

/// Convenience provider for the recruiter's own company profile.
final myCompanyProvider = FutureProvider<CompanyEntity?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user?.companyId == null) return null;
  return ref.watch(companyByIdProvider(user!.companyId!).future);
});

class CompanyController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;
  CompanyController(this.ref) : super(const AsyncData(null));

  Future<String?> createOrUpdateCompany(CompanyEntity company) async {
    state = const AsyncLoading();
    try {
      final firestore = ref.read(firestoreProvider);
      final col = firestore.collection(AppConstants.companiesCollection);
      final model = CompanyModel(
        id: company.id,
        name: company.name,
        logoUrl: company.logoUrl,
        coverUrl: company.coverUrl,
        industry: company.industry,
        about: company.about,
        website: company.website,
        location: company.location,
        size: company.size,
        foundedYear: company.foundedYear,
        benefits: company.benefits,
        rating: company.rating,
        reviewsCount: company.reviewsCount,
      );
      if (company.id.isEmpty) {
        final ref0 = await col.add(model.toJson());
        state = const AsyncData(null);
        return ref0.id;
      } else {
        await col.doc(company.id).set(model.toJson(), SetOptions(merge: true));
        state = const AsyncData(null);
        return company.id;
      }
    } catch (e) {
      state = AsyncError(e.toString(), StackTrace.current);
      return null;
    }
  }
}

final companyControllerProvider = StateNotifierProvider<CompanyController, AsyncValue<void>>((ref) {
  return CompanyController(ref);
});
