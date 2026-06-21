import '../../../../core/utils/result.dart';
import '../entities/user_entity.dart';
import '../../../../core/constants/app_constants.dart';

/// Contract the data layer must fulfil. The presentation layer (providers)
/// only ever talks to this interface, never to Firebase directly.
abstract class AuthRepository {
  Stream<UserEntity?> authStateChanges();

  Future<Result<UserEntity>> signIn({required String email, required String password});

  Future<Result<UserEntity>> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  });

  Future<Result<UserEntity>> signInWithGoogle();

  Future<Result<void>> sendPasswordResetEmail(String email);

  Future<Result<UserEntity>> getCurrentUser();

  Future<Result<void>> updateProfile(UserEntity user);

  Future<Result<void>> signOut();
}
