import 'dart:developer';

import 'package:ayumitra/src/core/data_state/data_state.dart';
import 'package:ayumitra/src/core/services/pdf_service.dart';
import 'package:ayumitra/src/features/bookings/domain/entity/branch.dart';
import 'package:ayumitra/src/features/bookings/domain/entity/patient.dart';
import 'package:ayumitra/src/features/bookings/domain/entity/treatment.dart';
import 'package:ayumitra/src/features/bookings/domain/repository/bookings_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';

class BookingsController extends GetxController {
  final BookingsRepository repository;
  final FlutterSecureStorage secureStorage;
  final PdfService pdfService;

  BookingsController({
    required this.repository,
    required this.secureStorage,
    required this.pdfService,
  });

  @override
  void onInit() {
    super.onInit();
    init();
  }

  String apiToken = '';

  Future getToken() async {
    apiToken = await secureStorage.read(key: 'token') ?? '';
    log('API TOKEN : $apiToken');
  }

  Future<void> init() async {
    await getToken();
    await fetchPatients();
  }

  Rx<Ds<List<Patient>>> patientsState = Rx(Initial());

  Rx<Ds<List<Branch>>> branchesState = Rx(Initial());

  Rx<Ds<List<Treatment>>> treatmentsState = Rx(Initial());

  Rx<Ds<bool>> registrationsState = Rx(Initial());

  RxList<Branch> branchList = RxList([]);

  Future preRequisites() async {
    await fetchBranches();
    await fetchTreatments();
  }

  Future<void> fetchPatients() async {
    patientsState.value = Loading();
    final result = await repository.getPatients(token: apiToken);
    result.fold((failure) => patientsState.value = Failed(e: failure.message), (
      data,
    ) {
      log('data : $data');
      return patientsState.value = Success(data: data);
    });
  }

  Future<void> fetchBranches() async {
    branchesState.value = Loading();
    final result = await repository.getBranches(token: apiToken);
    result.fold(
      (failure) {
        branchList.value = [];
        branchesState.value = Failed(e: failure.message);
      },
      (data) {
        log('branches : $branchList');
        branchList.value = data;
        branchesState.value = Success(data: data);
      },
    );
  }

  Future<void> fetchTreatments() async {
    treatmentsState.value = Loading();
    final result = await repository.getTreatments(token: apiToken);
    result.fold(
      (failure) => treatmentsState.value = Failed(e: failure.message),
      (data) => treatmentsState.value = Success(data: data),
    );
  }

  // book slot
  //

  final nameCtrl = TextEditingController();
  final whatsappCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final totalAmountCtrl = TextEditingController();
  final discountAmountCtrl = TextEditingController();
  final advanceAmountCtrl = TextEditingController();
  final balanceAmountCtrl = TextEditingController();

  final location = RxnString();
  final branch = RxnString();
  final treatments = <String>[].obs;

  final paymentOption = 0.obs;

  final treatmentDate = Rxn<DateTime>();
  final treatmentHour = RxnString();
  final treatmentMinute = RxnString();

  void setLocation(String? value) {
    location.value = value;
    log("Selected Location: $value");
  }

  void setBranch(String? value) {
    branch.value = value;
    log("Selected Branch: $value");
  }

  void addTreatment(String treatment) {
    treatments.add(treatment);
    log("Added Treatment: $treatment");
  }

  void setPaymentOption(int value) {
    paymentOption.value = value;
    log("Payment Option: $value");
  }

  void setTreatmentDate(DateTime? date) {
    treatmentDate.value = date;
    log("SET Treatment Date: ${treatmentDate.value}");
  }

  void setHour(String? hr) {
    treatmentHour.value = hr;
    log("Hour: $hr");
  }

  void setMinute(String? min) {
    treatmentMinute.value = min;
    log("Minute: $min");
  }

  RxBool addTreatments = RxBool(false);

  List<String> _validatePatientForm() {
    final errors = <String>[];
    log("VALIDATING: treatmentDate = ${treatmentDate.value}");

    if (nameCtrl.text.trim().isEmpty) {
      errors.add("Name is required");
    }
    if (whatsappCtrl.text.trim().isEmpty) {
      errors.add("Phone number is required");
    } else if (whatsappCtrl.text.trim().length != 10) {
      errors.add("Enter a valid 10-digit phone number");
    }
    if (addressCtrl.text.trim().isEmpty) {
      errors.add("Address is required");
    }

    if (branch.value == null || branch.value!.isEmpty) {
      errors.add("Please select a branch");
    }

    // if (treatments.isEmpty) {
    //   errors.add("Please select at least one treatment");
    // }

    if (totalAmountCtrl.text.trim().isEmpty) {
      errors.add("Total amount is required");
    } else {
      final total = double.tryParse(totalAmountCtrl.text);
      if (total == null || total <= 0) {
        errors.add("Total amount must be greater than 0");
      }
    }

    if (discountAmountCtrl.text.trim().isNotEmpty) {
      final discount = double.tryParse(discountAmountCtrl.text);
      if (discount == null || discount < 0) {
        errors.add("Invalid discount amount");
      }
    }

    if (advanceAmountCtrl.text.trim().isNotEmpty) {
      final advance = double.tryParse(advanceAmountCtrl.text);
      if (advance == null || advance < 0) {
        errors.add("Invalid advance amount");
      }
    }

    if (balanceAmountCtrl.text.trim().isEmpty) {
      errors.add("Balance amount is required");
    }

    if (treatmentDate.value == null) {
      log(treatmentDate.value.toString());
      errors.add("Please select a treatment date");
    }
    if (treatmentHour.value == null || treatmentMinute.value == null) {
      errors.add("Please select treatment time");
    }

    return errors;
  }

  void setAddTreatments() {
    addTreatments.value = !addTreatments.value;
  }

  Future<void> registerPatient() async {
    registrationsState.value = Loading();
    try {
      // final errors = _validatePatientForm();

      // if (errors.isNotEmpty) {
      //   Get.snackbar(
      //     "Validation Errors",
      //     errors.join("\n"),
      //     snackPosition: SnackPosition.BOTTOM,
      //     backgroundColor: Colors.red.withOpacity(0.7),
      //     colorText: Colors.white,
      //     duration: const Duration(seconds: 5),
      //   );
      //   return;
      // }

      final result = await repository.registerPatient(
        token: apiToken,
        data: {
          "id": "",
          "name": "Rahul MP",
          "excecutive": "John Doe",
          "payment": "Cash",
          "phone": "9876543210",
          "address": "123 Ayurvedic Street",
          "total_amount": 1000,
          "discount_amount": 100,
          "advance_amount": 500,
          "balance_amount": 400,
          "date_nd_time": "01/02/2024-10:24 AM",
          "male": "1,2",
          "female": "",
          "branch": "166",
          "treatments": "1,2",
        },
      );

      result.fold(
        (failure) {
          registrationsState.value = Failed(e: failure.message);
        },
        (data) async {
          registrationsState.value = Success(data: data);
        },
      );
    } catch (e) {
      registrationsState.value = Failed(e: e.toString());
    }
  }

  Future print() async {
    await Future.delayed(Duration(seconds: 2));
    final pdfBytes = pdfService.generatePatientPdf(
      patientName: "Salih T",
      phone: "+91 9876543210",
      address: "Nadakkave, Kozhikkode",
      bookedOn: "31/01/2024  12:12pm",
      treatmentDate: "21/02/2024",
      treatmentTime: "11:00 am",
      treatments: [
        {
          "name": "Panchakarma",
          "price": 230,
          "male": 4,
          "female": 4,
          "total": 2540,
        },
        {
          "name": "Njavara Kizhi Treatment",
          "price": 230,
          "male": 4,
          "female": 4,
          "total": 2540,
        },
        {
          "name": "Panchakarma",
          "price": 230,
          "male": 4,
          "female": 6,
          "total": 2540,
        },
      ],
      totalAmount: 7620,
      discount: 500,
      advance: 1200,
      balance: 5920,
    );

    await Printing.layoutPdf(onLayout: (format) async => pdfBytes);
  }
}
