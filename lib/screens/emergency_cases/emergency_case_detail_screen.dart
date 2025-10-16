import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../features/emergency_cases/models/emergency_case.dart';
import '../../features/emergency_cases/providers/emergency_cases_provider.dart';
import '../../features/messaging/providers/user_provider.dart';
import '../medical_reports/create_medical_report_screen.dart';

class EmergencyCaseDetailScreen extends StatelessWidget {
  final EmergencyCase emergencyCase;

  const EmergencyCaseDetailScreen({
    super.key,
    required this.emergencyCase,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Case Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareEmergencyCase(context),
            tooltip: 'Share',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emergency Type Badge
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _getEmergencyTypeColor(emergencyCase.emergencyType),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.emergency,
                    size: 48,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    emergencyCase.emergencyType.displayName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Patient Information
            _InfoCard(
              title: 'Patient Information',
              children: [
                _InfoRow(
                  icon: Icons.person,
                  label: 'Patient Name',
                  value: emergencyCase.patientName,
                ),
                _InfoRow(
                  icon: Icons.location_on,
                  label: 'Location',
                  value: emergencyCase.location,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Case Details
            _InfoCard(
              title: 'Case Details',
              children: [
                _InfoRow(
                  icon: Icons.description,
                  label: 'Description',
                  value: emergencyCase.description,
                  isMultiline: true,
                ),
                _InfoRow(
                  icon: Icons.access_time,
                  label: 'Created At',
                  value: DateFormat('MMM dd, yyyy • HH:mm:ss')
                      .format(emergencyCase.createdAt),
                ),
                _InfoRow(
                  icon: Icons.person_pin,
                  label: 'Created By',
                  value: emergencyCase.createdBy,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Status Information
            _InfoCard(
              title: 'Status',
              children: [
                _InfoRow(
                  icon: emergencyCase.isSynced
                      ? Icons.cloud_done
                      : Icons.cloud_off,
                  label: 'Sync Status',
                  value: emergencyCase.isSynced ? 'Synced' : 'Pending Sync',
                  valueColor:
                      emergencyCase.isSynced ? Colors.green : Colors.orange,
                ),
                if (emergencyCase.assignedDoctor != null)
                  _InfoRow(
                    icon: Icons.medical_services,
                    label: 'Assigned Doctor',
                    value: emergencyCase.assignedDoctor!,
                  ),
              ],
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Consumer<UserProvider>(
              builder: (context, userProvider, child) {
                final currentUser = userProvider.currentUser;
                final isNurse = currentUser?.role.name == 'nurse';

                if (isNurse) {
                  return Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _createMedicalReport(context),
                          icon: const Icon(Icons.medical_information),
                          label: const Text('Create Medical Report'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _assignDoctor(context),
                          icon: const Icon(Icons.person_add),
                          label: const Text('Assign Doctor'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  );
                } else {
                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _createMedicalReport(context),
                      icon: const Icon(Icons.medical_information),
                      label: const Text('Create Medical Report'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Color _getEmergencyTypeColor(EmergencyType type) {
    switch (type) {
      case EmergencyType.cardiacArrest:
        return Colors.red;
      case EmergencyType.trauma:
        return Colors.deepOrange;
      case EmergencyType.respiratoryDistress:
        return Colors.blue;
      case EmergencyType.stroke:
        return Colors.purple;
      case EmergencyType.seizure:
        return Colors.amber;
      case EmergencyType.allergicReaction:
        return Colors.pink;
      case EmergencyType.drugOverdose:
        return Colors.brown;
      case EmergencyType.bleeding:
        return Colors.redAccent;
      case EmergencyType.burn:
        return Colors.orange;
      case EmergencyType.other:
        return Colors.grey;
    }
  }

  void _shareEmergencyCase(BuildContext context) {
    final shareText = '''
Emergency Case: ${emergencyCase.emergencyType.displayName}
Patient: ${emergencyCase.patientName}
Location: ${emergencyCase.location}
Description: ${emergencyCase.description}
Created: ${DateFormat('MMM dd, yyyy • HH:mm').format(emergencyCase.createdAt)}
Created by: ${emergencyCase.createdBy}
''';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Share Emergency Case'),
        content: SelectableText(shareText),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _createMedicalReport(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateMedicalReportScreen(
          patientName: emergencyCase.patientName,
          emergencyCaseId: emergencyCase.id,
        ),
      ),
    );
  }

  void _assignDoctor(BuildContext context) {
    final userProvider = context.read<UserProvider>();
    final doctors = userProvider.doctors;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assign Doctor'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: doctors.length,
            itemBuilder: (context, index) {
              final doctor = doctors[index];
              return ListTile(
                leading: const Icon(Icons.medical_services),
                title: Text(doctor.name),
                subtitle: Text(doctor.email),
                onTap: () {
                  Navigator.of(context).pop();
                  _assignDoctorToCase(context, doctor.id);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _assignDoctorToCase(BuildContext context, String doctorId) async {
    try {
      final emergencyCasesProvider = context.read<EmergencyCasesProvider>();
      await emergencyCasesProvider.assignDoctor(emergencyCase.id, doctorId);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Doctor assigned successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error assigning doctor: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoCard({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool isMultiline;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.isMultiline = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment:
            isMultiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 20,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: valueColor ??
                            Theme.of(context).textTheme.bodyMedium?.color,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
