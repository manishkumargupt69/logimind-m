/// Represents a single job row in the bookingJobs payload.
class BookingJobEntry {
  final int id;
  final String serviceName;
  final String subServiceName;
  final String descriptions;
  final String jobName;
  final String jobType;
  final String jobLocation;
  final int sequence;
  final bool mandatory;
  final String instruction;

  const BookingJobEntry({
    required this.id,
    required this.serviceName,
    required this.subServiceName,
    required this.descriptions,
    required this.jobName,
    required this.jobType,
    required this.jobLocation,
    required this.sequence,
    this.mandatory = false,
    this.instruction = '',
  });

  Map<String, dynamic> toMap() => {
    "id": id,
    "serviceName": serviceName,
    "subServiceName": subServiceName,
    "from": "",
    "to": "",
    "mode": "",
    "transitTime": 0,
    "descriptions": descriptions,
    "jobName": jobName,
    "legBehavior": "",
    "jobType": jobType,
    "jobLocation": jobLocation,
    "sequence": sequence,
    "mandatory": mandatory,
    "bookingTask": <dynamic>[],
    "tasksCount": 0,
    "status": "Not due",
    "totalPackages": 0,
    "totalWeight": 0,
    "totalVolume": 0,
    if (instruction.isNotEmpty) "instruction": instruction,
  };
}
