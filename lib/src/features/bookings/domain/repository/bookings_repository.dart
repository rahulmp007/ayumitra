import 'package:ayumitra/src/core/error/failure.dart';
import 'package:ayumitra/src/features/bookings/domain/entity/branch.dart';
import 'package:ayumitra/src/features/bookings/domain/entity/patient.dart';
import 'package:ayumitra/src/features/bookings/domain/entity/treatment.dart';
import 'package:dartz/dartz.dart';

abstract class BookingsRepository {
  Future<Either<Failure, List<Patient>>> getPatients({required String token});
  Future<Either<Failure, List<Branch>>> getBranches({required String token});
  Future<Either<Failure, List<Treatment>>> getTreatments({
    required String token,
  });
  Future<Either<Failure,bool>> registerPatient({
    required String token,
    required Map<String, dynamic> data,
  });
}
