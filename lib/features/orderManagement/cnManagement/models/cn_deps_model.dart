class CnDepsSerialItem {
  final int slNo;
  final String ghuName;
  final String serialNo;
  final int depsCount;

  const CnDepsSerialItem({
    required this.slNo,
    required this.ghuName,
    required this.serialNo,
    this.depsCount = 0,
  });
}

class CnDepsIncidentItem {
  final int seq;
  final String caseNumber;
  final String incidentNumber;
  final String ghuSerial;
  final String locationEvent;
  final String incidentDate;
  final String reportedDate;
  final String depsType;
  final String damageType;
  final String damageSeverity;

  const CnDepsIncidentItem({
    required this.seq,
    required this.caseNumber,
    required this.incidentNumber,
    required this.ghuSerial,
    required this.locationEvent,
    required this.incidentDate,
    required this.reportedDate,
    required this.depsType,
    required this.damageType,
    required this.damageSeverity,
  });
}

class CnDepsDetailsResult {
  final String gcNumber;
  final List<CnDepsSerialItem> serials;
  final List<CnDepsIncidentItem> incidents;

  const CnDepsDetailsResult({
    required this.gcNumber,
    required this.serials,
    required this.incidents,
  });
}
