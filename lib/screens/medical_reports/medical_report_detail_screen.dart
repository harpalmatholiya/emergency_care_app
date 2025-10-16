import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../features/medical_reports/models/medical_report.dart';

class MedicalReportDetailScreen extends StatelessWidget {
  final MedicalReport report;

  const MedicalReportDetailScreen({
    super.key,
    required this.report,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Report Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareMedicalReport(context),
            tooltip: 'Share',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.medical_information,
                    size: 48,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Medical Report',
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
                  value: report.patientName,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Medical Information
            _InfoCard(
              title: 'Medical Information',
              children: [
                _InfoRow(
                  icon: Icons.medical_information,
                  label: 'Diagnosis',
                  value: report.diagnosis,
                  isMultiline: true,
                ),
                if (report.notes != null)
                  _InfoRow(
                    icon: Icons.note,
                    label: 'Additional Notes',
                    value: report.notes!,
                    isMultiline: true,
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Vital Signs
            if (report.vitals.isNotEmpty)
              _InfoCard(
                title: 'Vital Signs',
                children: [
                  if (report.vitals.containsKey('bloodPressure'))
                    _InfoRow(
                      icon: Icons.favorite,
                      label: 'Blood Pressure',
                      value: report.vitals['bloodPressure'].toString(),
                    ),
                  if (report.vitals.containsKey('heartRate'))
                    _InfoRow(
                      icon: Icons.favorite_border,
                      label: 'Heart Rate',
                      value: '${report.vitals['heartRate']} bpm',
                    ),
                  if (report.vitals.containsKey('temperature'))
                    _InfoRow(
                      icon: Icons.thermostat,
                      label: 'Temperature',
                      value: '${report.vitals['temperature']}°F',
                    ),
                  if (report.vitals.containsKey('oxygenSaturation'))
                    _InfoRow(
                      icon: Icons.air,
                      label: 'O₂ Saturation',
                      value: '${report.vitals['oxygenSaturation']}%',
                    ),
                ],
              ),
            if (report.vitals.isNotEmpty) const SizedBox(height: 16),

            // Report Details
            _InfoCard(
              title: 'Report Details',
              children: [
                _InfoRow(
                  icon: Icons.person,
                  label: 'Reported By',
                  value: report.nurseName,
                ),
                _InfoRow(
                  icon: Icons.medical_services,
                  label: 'Assigned To',
                  value: report.doctorName,
                ),
                _InfoRow(
                  icon: Icons.access_time,
                  label: 'Created At',
                  value: DateFormat('MMM dd, yyyy • HH:mm:ss')
                      .format(report.createdAt),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Status Information
            _InfoCard(
              title: 'Status',
              children: [
                _InfoRow(
                  icon: report.isSynced ? Icons.cloud_done : Icons.cloud_off,
                  label: 'Sync Status',
                  value: report.isSynced ? 'Synced' : 'Pending Sync',
                  valueColor: report.isSynced ? Colors.green : Colors.orange,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _shareMedicalReport(BuildContext context) {
    final vitalsText = report.vitals.isNotEmpty
        ? '\nVital Signs:\n${report.vitals.entries.map((e) => '${e.key}: ${e.value}').join('\n')}'
        : '';

    final notesText = report.notes != null ? '\nNotes: ${report.notes}' : '';

    final shareText = '''
Medical Report
Patient: ${report.patientName}
Diagnosis: ${report.diagnosis}$vitalsText$notesText
Reported by: ${report.nurseName}
Assigned to: ${report.doctorName}
Created: ${DateFormat('MMM dd, yyyy • HH:mm').format(report.createdAt)}
''';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Share Medical Report'),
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
