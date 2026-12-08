import '../models/attendance_event.dart';

class AttendanceService {
  final List<Employee> _employees = [
    const Employee(
      employeeNumber: 'EMP-0012',
      fullName: 'Aminata Diallo',
      profession: 'Comptable Senior',
      department: 'Finance & Comptabilité',
      siteName: 'Siège Dakar Plateau',
      role: UserRole.employee,
    ),
    const Employee(
      employeeNumber: 'EMP-0045',
      fullName: 'Moussa Ndiaye',
      profession: 'Logisticien',
      department: 'Logistique',
      siteName: 'Entrepôt Rufisque',
      role: UserRole.siteManager,
    ),
    const Employee(
      employeeNumber: 'EMP-0078',
      fullName: 'Fatou Sow',
      profession: 'Superviseure Opérations',
      department: 'Opérations',
      siteName: 'Siège Dakar Plateau',
      role: UserRole.employee,
    ),
    const Employee(
      employeeNumber: 'EMP-0091',
      fullName: 'Ibrahima Fall',
      profession: 'Chauffeur-Livreur',
      department: 'Distribution',
      siteName: 'Agence Pikine',
      role: UserRole.employee,
    ),
    const Employee(
      employeeNumber: 'EMP-0104',
      fullName: 'Cheikh Tidiane Ba',
      profession: 'Ingénieur Sécurité',
      department: 'IT & Sécurité',
      siteName: 'Siège Dakar Plateau',
      role: UserRole.auditor,
    ),
  ];

  final List<AttendanceEvent> _events = [
    AttendanceEvent(
      eventId: 'EVT-001',
      employeeNumber: 'EMP-0012',
      employeeName: 'Aminata Diallo',
      profession: 'Comptable Senior',
      department: 'Finance & Comptabilité',
      siteName: 'Siège Dakar Plateau',
      eventType: 'CLOCK_IN',
      occurredAt: DateTime.now().subtract(const Duration(hours: 3, minutes: 12)),
      method: 'NFC',
      biometricResult: 'PASSED',
      status: AttendanceStatus.accepted,
    ),
    AttendanceEvent(
      eventId: 'EVT-002',
      employeeNumber: 'EMP-0045',
      employeeName: 'Moussa Ndiaye',
      profession: 'Logisticien',
      department: 'Logistique',
      siteName: 'Entrepôt Rufisque',
      eventType: 'CLOCK_IN',
      occurredAt: DateTime.now().subtract(const Duration(hours: 2, minutes: 45)),
      method: 'QR_FALLBACK',
      biometricResult: 'NOT_APPLICABLE',
      fallbackReason: 'Carte NFC oubliée — validé par chef de site',
      status: AttendanceStatus.fallbackQr,
    ),
    AttendanceEvent(
      eventId: 'EVT-003',
      employeeNumber: 'EMP-0078',
      employeeName: 'Fatou Sow',
      profession: 'Superviseure Opérations',
      department: 'Opérations',
      siteName: 'Siège Dakar Plateau',
      eventType: 'CLOCK_OUT',
      occurredAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 20)),
      method: 'NFC',
      biometricResult: 'PASSED',
      status: AttendanceStatus.pendingReview,
    ),
    AttendanceEvent(
      eventId: 'EVT-004',
      employeeNumber: 'EMP-0091',
      employeeName: 'Ibrahima Fall',
      profession: 'Chauffeur-Livreur',
      department: 'Distribution',
      siteName: 'Agence Pikine',
      eventType: 'CLOCK_IN',
      occurredAt: DateTime.now().subtract(const Duration(minutes: 40)),
      method: 'NFC',
      biometricResult: 'FAILED',
      status: AttendanceStatus.rejected,
    ),
    AttendanceEvent(
      eventId: 'EVT-0104',
      employeeNumber: 'EMP-0104',
      employeeName: 'Cheikh Tidiane Ba',
      profession: 'Ingénieur Sécurité',
      department: 'IT & Sécurité',
      siteName: 'Siège Dakar Plateau',
      eventType: 'CLOCK_IN',
      occurredAt: DateTime.now().subtract(const Duration(minutes: 15)),
      method: 'NFC',
      biometricResult: 'PASSED',
      status: AttendanceStatus.accepted,
    ),
  ];

  final List<AuditLogEntry> _auditLogs = [
    AuditLogEntry(
      logId: 'AUD-901',
      timestamp: DateTime.now().subtract(const Duration(hours: 2, minutes: 44)),
      actorRole: 'TERMINAL_RUFISQUE_01',
      action: 'QR_FALLBACK_USED',
      targetId: 'EVT-002',
      details: 'Pointage secours QR déclenché pour EMP-0045 (Moussa Ndiaye).',
    ),
  ];

  Future<List<AttendanceEvent>> fetchEvents({required UserRole role}) async {
    await Future.delayed(const Duration(milliseconds: 150));
    switch (role) {
      case UserRole.employee:
        return _events.where((e) => e.employeeNumber == 'EMP-0012').toList();
      case UserRole.siteManager:
        // Le chef de site ne voit que son site (ici Entrepôt Rufisque)
        return _events.where((e) => e.siteName == 'Entrepôt Rufisque').toList();
      case UserRole.superAdmin:
        return [];
      case UserRole.hrManager:
      case UserRole.auditor:
        return List.unmodifiable(_events);
    }
  }

  List<String> getAvailableProfessions() {
    final set = _events.map((e) => e.profession).toSet().toList()..sort();
    return ['Toutes les professions', ...set];
  }

  Future<void> addActor({
    required String fullName,
    required String profession,
    required String department,
    required String siteName,
    required UserRole role,
  }) async {
    final nextNum = 110 + _employees.length;
    final empId = 'EMP-0$nextNum';
    final evtId = 'EVT-00${_events.length + 1}';

    _employees.add(
      Employee(
        employeeNumber: empId,
        fullName: fullName,
        profession: profession,
        department: department,
        siteName: siteName,
        role: role,
      ),
    );

    _events.insert(
      0,
      AttendanceEvent(
        eventId: evtId,
        employeeNumber: empId,
        employeeName: fullName,
        profession: profession,
        department: department,
        siteName: siteName,
        eventType: 'CLOCK_IN',
        occurredAt: DateTime.now(),
        method: 'NFC',
        biometricResult: 'PASSED',
        status: AttendanceStatus.accepted,
      ),
    );

    _auditLogs.add(
      AuditLogEntry(
        logId: 'AUD-${902 + _auditLogs.length}',
        timestamp: DateTime.now(),
        actorRole: 'RESPONSABLE_RH',
        action: 'EMPLOYEE_CREATED',
        targetId: empId,
        details: 'Ajout de $fullName ($profession) sur le site $siteName.',
      ),
    );
  }

  Future<List<AuditLogEntry>> fetchAuditLogs() async {
    return List.unmodifiable(_auditLogs.reversed);
  }

  Future<void> approveEvent(String eventId, UserRole actor) async {
    if (actor != UserRole.hrManager && actor != UserRole.siteManager) return;
    final index = _events.indexWhere((e) => e.eventId == eventId);
    if (index != -1) {
      final target = _events[index];
      _events[index] = target.copyWith(status: AttendanceStatus.accepted);
      _auditLogs.add(
        AuditLogEntry(
          logId: 'AUD-${902 + _auditLogs.length}',
          timestamp: DateTime.now(),
          actorRole: actor.name.toUpperCase(),
          action: 'ANOMALY_APPROVED',
          targetId: eventId,
          details: 'Validation de ${target.employeeName} (${target.profession}).',
        ),
      );
    }
  }
}