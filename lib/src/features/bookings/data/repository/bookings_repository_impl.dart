import 'dart:developer';

import 'package:ayumitra/src/core/error/failure.dart';
import 'package:ayumitra/src/core/url.dart';
import 'package:ayumitra/src/features/bookings/data/models/branch_model.dart';
import 'package:ayumitra/src/features/bookings/data/models/patient_model.dart';
import 'package:ayumitra/src/features/bookings/data/models/treatment_model.dart';
import 'package:ayumitra/src/features/bookings/domain/entity/branch.dart';
import 'package:ayumitra/src/features/bookings/domain/entity/patient.dart';
import 'package:ayumitra/src/features/bookings/domain/entity/treatment.dart';
import 'package:dartz/dartz.dart';

import 'package:ayumitra/src/core/network/api_client.dart';
import 'package:ayumitra/src/features/bookings/domain/repository/bookings_repository.dart';

class BookingsRepositoryImpl implements BookingsRepository {
  final ApiClient client;
  BookingsRepositoryImpl({required this.client});

  @override
  Future<Either<Failure, List<Patient>>> getPatients({
    required String token,
  }) async {
    log('fetching patients.........');
    try {
      final response = await client.get(
        url: "${Url.baseUrl}/${Url.patientList}",
        headers: {"Authorization": "Bearer $token"},
      );

      if (response['status'] == true) {
        final rawPatients = response['patient'];

        if (rawPatients != null && rawPatients is List) {
          final patients = rawPatients
              .take(20)
              .map(
                (e) => PatientModel.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ).toEntity(),
              )
              .toList();
          log('patients : $patients');
          return Right(patients);
        } else {
          return Right([]);
        }
      } else {
        return Left(Failure(message: "Failed to fetch patients"));
      }
    } catch (e) {
      return Left(Failure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Branch>>> getBranches({
    required String token,
  }) async {
    try {
      final response = await client.get(
        url: "${Url.baseUrl}/${Url.branches}",
        headers: {"Authorization": "Bearer $token"},
      );

      log(response.toString());
      if (response['status'] == true) {
        final branches = (response['branches'] as List<dynamic>)
            .map((e) => BranchModel.fromJson(e))
            .toList();

        return Right(branches);
      } else {
        return Left(Failure(message: "Failed to fetch branches"));
      }
    } catch (e) {
      log(e.toString());
      return Left(Failure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Treatment>>> getTreatments({
    required String token,
  }) async {
    try {
      final response = await client.get(
        url: "${Url.baseUrl}${Url.treatments}",
        headers: {"Authorization": "Bearer $token"},
      );
      if (response['status'] == true) {
        final treatments = (response as List<dynamic>)
            .map((e) => TreatmentModel.fromJson(e))
            .toList();
        return Right(treatments);
      } else {
        return Left(Failure(message: "Failed to fetch treatments"));
      }
    } catch (e) {
      return Left(Failure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> registerPatient({
    required String token,
    required Map<String, dynamic> data,
  }) async {
    try {
      log('here : $data');
      // final response = await client.post(
      //   url: "${Url.baseUrl}/${Url.patientUpdate}",
      //   headers: {
      //     "Authorization": "Bearer $token",
      //     "Content-Type": "application/json",
      //   },
      //   data: data,
      //   asForm: true,
      // );

      await Future.delayed(Duration(seconds: 2));

      return Right(true);
    } catch (e) {
      log('err : $e');
      return Left(Failure(message: e.toString()));
    }
  }
}
