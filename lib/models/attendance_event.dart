enum UserRole {
  superAdmin,  // Super administrateur plateforme
  hrManager,   // Responsable RH
  siteManager, // Chef de site (supervise son site terrain)
  employee,    // Employé
  auditor,     // Auditeur (lecture seule)
}

enum AttendanceStatus {
  accepted,      // NFC + Biométrie OK
  rejected,      // Carte révoquée ou biométrie échouée
  pendingReview, // Anomalie (ex: sortie sans entrée)
  fallbackQr,    // Secours QR code utilisé
  duplicate,     // Requête rejouée ignorée
}

class Employee {
  final String employeeNumber;
  final String fullName;
  final String profession; // Ex: Comptable, Logisticien, Technicien NFC...
  final String department;
  final String siteName;
  final UserRole role;

  const Employee({
    required this.employeeNumber,
    required this.fullName,
    required this.profession,
    required this.department,
    required this.siteName,
    required this.role,
  });
}

class AttendanceEvent {
  final String eventId;
  final String employeeNumber;
  final String employeeName;
  final String profession;
  final String department;
  final String siteName;
  final String eventType;       // CLOCK_IN, CLOCK_OUT
  final DateTime occurredAt;
  final String method;          // NFC ou QR_FALLBACK
  final String biometricResult; // PASSED, FAILED, NOT_APPLICABLE
  final String? fallbackReason;
  final AttendanceStatus status;

  const AttendanceEvent({
    required this.eventId,
    required this.employeeNumber,
    required this.employeeName,
    required this.profession,
    required this.department,
    required this.siteName,
    required this.eventType,
    required this.occurredAt,
    required this.method,
    required this.biometricResult,
    this.fallbackReason,
    required this.status,
  });

  AttendanceEvent copyWith({AttendanceStatus? status}) {
    return AttendanceEvent(
      eventId: eventId,
      employeeNumber: employeeNumber,
      employeeName: employeeName,
      profession: profession,
      department: department,
      siteName: siteName,
      eventType: eventType,
      occurredAt: occurredAt,
      method: method,
      biometricResult: biometricResult,
      fallbackReason: fallbackReason,
      status: status ?? this.status,
    );
  }
}

class AuditLogEntry {
  final String logId;
  final DateTime timestamp;
  final String actorRole;
  final String action;
  final String targetId;
  final String details;

  const AuditLogEntry({
    required this.logId,
    required this.timestamp,
    required this.actorRole,
    required this.action,
    required this.targetId,
    required this.details,
  });
}