import 'package:get/get.dart';

class AdditionalServiceEntry {
  String serviceName;
  String subServiceId;
  String subServiceName;
  final List<Map<String, dynamic>> jobs;
  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();

  AdditionalServiceEntry({
    required this.serviceName,
    required this.subServiceId,
    required this.subServiceName,
    required this.jobs,
  });
}