import 'package:ayumitra/src/core/error/failure.dart';
import 'package:ayumitra/src/features/auth/domain/entity/user.dart';
import 'package:dartz/dartz.dart';

abstract class AuthRepository {
  Future<Either<Failure, User>> login({
    required String username,
    required String password,
  });
}
