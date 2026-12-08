import 'package:flutter/material.dart';
import '../models/attendance_event.dart';

class AddEmployeeDialog extends StatefulWidget {
  final void Function({
    required String fullName,
    required String profession,
    required String department,
    required String siteName,
    required UserRole role,
  }) onSubmit;

  const AddEmployeeDialog({super.key, required this.onSubmit});

  @override
  State<AddEmployeeDialog> createState() => _AddEmployeeDialogState();
}

class _AddEmployeeDialogState extends State<AddEmployeeDialog> {
  final _nameCtrl = TextEditingController();
  final _professionCtrl = TextEditingController();
  final _deptCtrl = TextEditingController(text: 'Opérations');
  String _selectedSite = 'Siège Dakar Plateau';
  UserRole _selectedRole = UserRole.employee;

  final _sites = ['Siège Dakar Plateau', 'Entrepôt Rufisque', 'Agence Pikine'];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Enrôler un nouvel acteur & carte NFC'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Nom complet (ex: Ousmane Diop)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _professionCtrl,
              decoration: const InputDecoration(labelText: 'Profession (ex: Technicien Réseau)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _deptCtrl,
              decoration: const InputDecoration(labelText: 'Département'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedSite,
              decoration: const InputDecoration(labelText: 'Site d\'affectation'),
              items: _sites.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (v) => setState(() => _selectedSite = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<UserRole>(
              initialValue: _selectedRole,
              decoration: const InputDecoration(labelText: 'Rôle système'),
              items: const [
                DropdownMenuItem(value: UserRole.employee, child: Text('Employé')),
                DropdownMenuItem(value: UserRole.siteManager, child: Text('Chef de Site')),
                DropdownMenuItem(value: UserRole.auditor, child: Text('Auditeur')),
              ],
              onChanged: (v) => setState(() => _selectedRole = v!),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () {
            if (_nameCtrl.text.trim().isEmpty || _professionCtrl.text.trim().isEmpty) return;
            widget.onSubmit(
              fullName: _nameCtrl.text.trim(),
              profession: _professionCtrl.text.trim(),
              department: _deptCtrl.text.trim(),
              siteName: _selectedSite,
              role: _selectedRole,
            );
            Navigator.pop(context);
          },
          child: const Text('Enregistrer & Activer NFC'),
        ),
      ],
    );
  }
}