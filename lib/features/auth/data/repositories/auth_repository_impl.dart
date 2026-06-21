import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

/// Converts low-level [AuthRemoteDataSource] exceptions into typed
/// [Failure]s wrapped in a [Result], so the presentation layer never
/// has to deal with try/catch around Firebase types.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  AuthRepositoryImpl(this.remote);

  @override
  Stream<UserEntity?> authStateChanges() => remote.authStateChanges();

  @override
  Future<Result<UserEntity>> signIn({required String email, required String password}) async {
    try {
      final user = await remote.signIn(email, password);
      return Success(user);
    } on AuthException catch (e) {
      return Error(AuthFailure(e.message));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<UserEntity>> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    try {
      final user = await remote.signUp(name, email, password, role);
      return Success(user);
    } on AuthException catch (e) {
      return Error(AuthFailure(e.message));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<UserEntity>> signInWithGoogle() async {
    try {
      final user = await remote.signInWithGoogle();
      return Success(user);
    } on AuthException catch (e) {
      return Error(AuthFailure(e.message));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> sendPasswordResetEmail(String email) async {
    try {
      await remote.sendPasswordResetEmail(email);
      return const Success(null);
    } on AuthException catch (e) {
      return Error(AuthFailure(e.message));
    }
  }

  @override
  Future<Result<UserEntity>> getCurrentUser() async {
    try {
      final user = await remote.getCurrentUser();
      return Success(user);
    } on AuthException catch (e) {
      return Error(AuthFailure(e.message));
    }
  }

  @override
  Future<Result<void>> updateProfile(UserEntity user) async {
    try {
      await remote.updateProfile(UserModel.fromEntity(user));
      return const Success(null);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await remote.signOut();
      return const Success(null);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }
}
