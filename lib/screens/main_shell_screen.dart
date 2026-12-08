import 'package:flutter/material.dart';
import '../models/attendance_event.dart';
import '../services/attendance_service.dart';
import '../widgets/add_employee_dialog.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final AttendanceService _service = AttendanceService();
  UserRole _currentRole = UserRole.hrManager;
  int _selectedNavIndex = 0;

  List<AttendanceEvent> _events = [];
  List<AuditLogEntry> _auditLogs = [];
  bool _isLoading = true;

  // Filtres combinés
  String _statusFilter = 'ALL';
  String _selectedProfession = 'Toutes les professions';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final events = await _service.fetchEvents(role: _currentRole);
    final logs = await _service.fetchAuditLogs();
    setState(() {
      _events = events;
      _auditLogs = logs;
      _isLoading = false;
    });
  }

  String _formatTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  String _roleLabel(UserRole role) {
    switch (role) {
      case UserRole.superAdmin:
        return 'Super Admin Plateforme';
      case UserRole.hrManager:
        return 'Responsable RH';
      case UserRole.siteManager:
        return 'Chef de Site (Rufisque)';
      case UserRole.employee:
        return 'Employé (Aminata D.)';
      case UserRole.auditor:
        return 'Auditeur (Lecture seule)';
    }
  }

  Color _roleBadgeColor(UserRole role) {
    switch (role) {
      case UserRole.superAdmin:
        return Colors.deepPurple;
      case UserRole.hrManager:
        return const Color(0xFF0F766E);
      case UserRole.siteManager:
        return Colors.orange.shade800;
      case UserRole.employee:
        return Colors.blue.shade700;
      case UserRole.auditor:
        return Colors.blueGrey.shade700;
    }
  }

  List<AttendanceEvent> get _filteredEvents {
    return _events.where((e) {
      final matchesName = _searchQuery.isEmpty ||
          e.employeeName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          e.employeeNumber.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesProfession = _selectedProfession == 'Toutes les professions' ||
          e.profession == _selectedProfession;

      if (!matchesName || !matchesProfession) return false;

      switch (_statusFilter) {
        case 'ACTION_REQUIRED':
          return e.status == AttendanceStatus.pendingReview ||
              e.status == AttendanceStatus.fallbackQr;
        case 'QR':
          return e.method == 'QR_FALLBACK';
        case 'REJECTED':
          return e.status == AttendanceStatus.rejected;
        default:
          return true;
      }
    }).toList();
  }

  void _openAddActorModal() {
    showDialog(
      context: context,
      builder: (_) => AddEmployeeDialog(
        onSubmit: ({
          required fullName,
          required profession,
          required department,
          required siteName,
          required role,
        }) async {
          await _service.addActor(
            fullName: fullName,
            profession: profession,
            department: department,
            siteName: siteName,
            role: role,
          );
          await _loadData();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('$fullName ($profession) ajouté et enrôlé.')),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      body: Row(
        children: [
          if (isWide) _buildSideRail(),
          Expanded(
            child: Column(
              children: [
                _buildTopHeader(),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _buildCurrentView(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSideRail() {
    final destinations = <NavigationRailDestination>[
      const NavigationRailDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard),
        label: Text('Pointages'),
      ),
      if (_currentRole == UserRole.hrManager || _currentRole == UserRole.auditor)
        const NavigationRailDestination(
          icon: Icon(Icons.verified_user_outlined),
          selectedIcon: Icon(Icons.verified_user),
          label: Text('Journal Audit'),
        ),
    ];

    final safeIndex = _selectedNavIndex >= destinations.length ? 0 : _selectedNavIndex;

    return Container(
      color: const Color(0xFF0F172A),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF14B8A6).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.nfc_rounded, color: Color(0xFF2DD4BF), size: 30),
          ),
          const SizedBox(height: 8),
          const Text(
            'POINTAGE\nNFC',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 11,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: NavigationRail(
              backgroundColor: Colors.transparent,
              selectedIndex: safeIndex,
              onDestinationSelected: (idx) => setState(() => _selectedNavIndex = idx),
              labelType: NavigationRailLabelType.all,
              indicatorColor: const Color(0xFF14B8A6).withValues(alpha: 0.25),
              selectedIconTheme: const IconThemeData(color: Color(0xFF2DD4BF)),
              unselectedIconTheme: const IconThemeData(color: Colors.white60),
              selectedLabelTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
              unselectedLabelTextStyle: const TextStyle(color: Colors.white60, fontSize: 12),
              destinations: destinations,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader() {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Teranga Logistique SA',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
              ),
              Text(
                'Tenant ID: SN-DKR-001 • Conformité CDP Active',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
          const Spacer(),
          if (_currentRole == UserRole.hrManager) ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0F172A)),
              onPressed: _openAddActorModal,
              icon: const Icon(Icons.person_add_alt_1, size: 18),
              label: const Text('Nouvel acteur'),
            ),
            const SizedBox(width: 14),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: _roleBadgeColor(_currentRole).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: _roleBadgeColor(_currentRole).withValues(alpha: 0.3)),
            ),
            child: DropdownButton<UserRole>(
              value: _currentRole,
              underline: const SizedBox(),
              isDense: true,
              icon: Icon(Icons.keyboard_arrow_down, color: _roleBadgeColor(_currentRole)),
              style: TextStyle(color: _roleBadgeColor(_currentRole), fontWeight: FontWeight.w700, fontSize: 13),
              onChanged: (newRole) {
                if (newRole != null) {
                  _currentRole = newRole;
                  _selectedNavIndex = 0;
                  _statusFilter = 'ALL';
                  _selectedProfession = 'Toutes les professions';
                  _loadData();
                }
              },
              items: UserRole.values
                  .map((role) => DropdownMenuItem(value: role, child: Text(_roleLabel(role))))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentView() {
    if (_currentRole == UserRole.superAdmin) return _buildSuperAdminView();
    if (_selectedNavIndex == 1 && (_currentRole == UserRole.hrManager || _currentRole == UserRole.auditor)) {
      return _buildAuditLogView();
    }
    return _buildDashboardView();
  }

  Widget _buildDashboardView() {
    final acceptedCount = _events.where((e) => e.status == AttendanceStatus.accepted).length;
    final pendingCount = _events
        .where((e) => e.status == AttendanceStatus.pendingReview || e.status == AttendanceStatus.fallbackQr)
        .length;
    final qrCount = _events.where((e) => e.method == 'QR_FALLBACK').length;
    final rejectedCount = _events.where((e) => e.status == AttendanceStatus.rejected).length;

    final professions = _service.getAvailableProfessions();
    if (!professions.contains(_selectedProfession)) {
      _selectedProfession = 'Toutes les professions';
    }

    final filtered = _filteredEvents;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildKpiCard('Pointages Validés', '$acceptedCount', Icons.check_circle_outline, Colors.teal),
              _buildKpiCard('Anomalies à traiter', '$pendingCount', Icons.warning_amber_rounded, Colors.orange.shade800),
              _buildKpiCard('Secours QR Actifs', '$qrCount', Icons.qr_code_scanner, Colors.deepOrange),
              _buildKpiCard('Rejets Biométriques', '$rejectedCount', Icons.gpp_bad_outlined, Colors.red.shade700),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Journal des Pointages',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    // Filtre par Nom / Matricule
                    SizedBox(
                      width: 240,
                      child: TextField(
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: InputDecoration(
                          hintText: 'Filtrer par nom...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          isDense: true,
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                    // Filtre par Profession
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade400),
                      ),
                      child: DropdownButton<String>(
                        value: _selectedProfession,
                        underline: const SizedBox(),
                        items: professions
                            .map((prof) => DropdownMenuItem(value: prof, child: Text(prof, style: const TextStyle(fontSize: 13))))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedProfession = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    _buildFilterChip('Tous (${_events.length})', 'ALL'),
                    _buildFilterChip('À valider ($pendingCount)', 'ACTION_REQUIRED'),
                    _buildFilterChip('Secours QR ($qrCount)', 'QR'),
                    _buildFilterChip('Rejetés ($rejectedCount)', 'REJECTED'),
                  ],
                ),
                const Divider(height: 24),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: Text('Aucun acteur ne correspond à ce filtre nom / profession.')),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade200),
                    itemBuilder: (context, index) => _buildEventRow(filtered[index]),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
              Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String key) {
    final selected = _statusFilter == key;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: const Color(0xFF0F766E).withValues(alpha: 0.15),
      onSelected: (_) => setState(() => _statusFilter = key),
    );
  }

  Widget _buildEventRow(AttendanceEvent e) {
    final canApprove = (_currentRole == UserRole.hrManager || _currentRole == UserRole.siteManager) &&
        (e.status == AttendanceStatus.pendingReview || e.status == AttendanceStatus.fallbackQr);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_formatTime(e.occurredAt), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                Text(
                  e.eventType == 'CLOCK_IN' ? 'ENTRÉE' : 'SORTIE',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.teal),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(e.employeeName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        e.profession,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.indigo.shade800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text('${e.employeeNumber} • ${e.department}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                if (e.fallbackReason != null)
                  Text('⚠ ${e.fallbackReason}', style: const TextStyle(fontSize: 12, color: Colors.deepOrange)),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.siteName, style: const TextStyle(fontSize: 13)),
                Text('${e.method} • Bio: ${e.biometricResult}', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
              ],
            ),
          ),
          SizedBox(
            width: 140,
            child: Align(
              alignment: Alignment.centerRight,
              child: canApprove
                  ? FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0F766E)),
                      onPressed: () async {
                        await _service.approveEvent(e.eventId, _currentRole);
                        await _loadData();
                      },
                      child: const Text('Valider'),
                    )
                  : _buildStatusPill(e.status),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill(AttendanceStatus status) {
    late Color color;
    late String label;
    switch (status) {
      case AttendanceStatus.accepted:
        color = Colors.teal;
        label = 'VALIDÉ';
        break;
      case AttendanceStatus.fallbackQr:
        color = Colors.orange.shade800;
        label = 'SECOURS QR';
        break;
      case AttendanceStatus.pendingReview:
        color = Colors.amber.shade900;
        label = 'ANOMALIE';
        break;
      case AttendanceStatus.rejected:
      case AttendanceStatus.duplicate:
        color = Colors.red.shade700;
        label = 'REJETÉ';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 11)),
    );
  }

  Widget _buildAuditLogView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _auditLogs.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final log = _auditLogs[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blueGrey.shade100,
                child: const Icon(Icons.verified_outlined, color: Color(0xFF0F172A), size: 20),
              ),
              title: Text('${log.action} — Cible : ${log.targetId}', style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${log.details}\nActeur : ${log.actorRole}'),
              trailing: Text(_formatTime(log.timestamp)),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSuperAdminView() {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Card(
        child: ListTile(
          leading: Icon(Icons.business, color: Colors.indigo),
          title: Text('Teranga Logistique SA — Tenant #SN-DKR-001'),
          subtitle: Text('Données nominatives RH masquées par défaut (conformité CDP).'),
        ),
      ),
    );
  }
}