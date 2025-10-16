import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../features/messaging/providers/user_provider.dart';
import '../features/messaging/models/user.dart';
import '../services/connectivity_service.dart';
import '../services/sync_service.dart';
import '../services/notification_service.dart';
import '../features/emergency_cases/providers/emergency_cases_provider.dart';
import '../features/emergency_cases/models/emergency_case.dart';
import '../features/medical_reports/providers/medical_reports_provider.dart';
import '../features/medical_reports/models/medical_report.dart';
import '../features/messaging/providers/messaging_provider.dart';
import '../features/messaging/models/message.dart';
import '../core/database/hive_service.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  bool _isSyncing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          final currentUser = userProvider.currentUser;

          if (currentUser == null) {
            return const Center(
              child: Text('No user selected'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Profile Header
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor:
                                  _getUserRoleColor(currentUser.role),
                              child: Text(
                                currentUser.name
                                    .split(' ')
                                    .map((n) => n[0])
                                    .take(2)
                                    .join(),
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          currentUser.name,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getUserRoleColor(currentUser.role)
                                .withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            currentUser.role.displayName,
                            style: TextStyle(
                              color: _getUserRoleColor(currentUser.role),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          currentUser.email,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Statistics
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Statistics',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 16),
                        Consumer3<EmergencyCasesProvider,
                            MedicalReportsProvider, MessagingProvider>(
                          builder: (context, emergencyProvider, reportsProvider,
                              messagingProvider, child) {
                            final emergencyCases = currentUser.role ==
                                    UserRole.nurse
                                ? emergencyProvider
                                    .getEmergencyCasesByCreator(currentUser.id)
                                : <dynamic>[];

                            final medicalReports = currentUser.role ==
                                    UserRole.nurse
                                ? reportsProvider
                                    .getMedicalReportsByNurse(currentUser.id)
                                : reportsProvider
                                    .getMedicalReportsByDoctor(currentUser.id);

                            final messages = messagingProvider
                                .getMessagesForUser(currentUser.id);
                            final unreadMessages = messagingProvider
                                .getUnreadMessagesForUser(currentUser.id);

                            return Column(
                              children: [
                                _StatRow(
                                  icon: Icons.emergency,
                                  label: 'Emergency Cases',
                                  value: emergencyCases.length.toString(),
                                  color: Colors.red,
                                ),
                                _StatRow(
                                  icon: Icons.medical_information,
                                  label: 'Medical Reports',
                                  value: medicalReports.length.toString(),
                                  color: Colors.blue,
                                ),
                                _StatRow(
                                  icon: Icons.message,
                                  label: 'Messages Sent',
                                  value: messages
                                      .where(
                                          (m) => m.senderId == currentUser.id)
                                      .length
                                      .toString(),
                                  color: Colors.green,
                                ),
                                _StatRow(
                                  icon: Icons.mark_email_unread,
                                  label: 'Unread Messages',
                                  value: unreadMessages.length.toString(),
                                  color: Colors.orange,
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // System Information
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'System Information',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 16),
                        Consumer2<ConnectivityService, SyncService>(
                          builder: (context, connectivityService, syncService,
                              child) {
                            return Column(
                              children: [
                                _InfoRow(
                                  icon: connectivityService.isConnected
                                      ? Icons.wifi
                                      : Icons.wifi_off,
                                  label: 'Connection Status',
                                  value: connectivityService.isConnected
                                      ? 'Connected'
                                      : 'Offline',
                                  valueColor: connectivityService.isConnected
                                      ? Colors.green
                                      : Colors.orange,
                                ),
                                _InfoRow(
                                  icon: Icons.sync,
                                  label: 'Sync Status',
                                  value: syncService.isSyncing
                                      ? 'Syncing...'
                                      : 'Idle',
                                  valueColor: syncService.isSyncing
                                      ? Colors.blue
                                      : Colors.grey,
                                ),
                                if (syncService.lastSyncTime != null)
                                  _InfoRow(
                                    icon: Icons.access_time,
                                    label: 'Last Sync',
                                    value: DateFormat('MMM dd, HH:mm').format(
                                      DateTime.parse(syncService.lastSyncTime!),
                                    ),
                                  ),
                                if (syncService.pendingItems > 0)
                                  _InfoRow(
                                    icon: Icons.pending_actions,
                                    label: 'Pending Items',
                                    value: syncService.pendingItems.toString(),
                                    valueColor: Colors.orange,
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // User Selection
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Switch User',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 16),
                        ...userProvider.users.map((user) => ListTile(
                              leading: CircleAvatar(
                                radius: 16,
                                backgroundColor: _getUserRoleColor(user.role),
                                child: Text(
                                  user.name
                                      .split(' ')
                                      .map((n) => n[0])
                                      .take(2)
                                      .join(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(user.name),
                              subtitle: Text(user.role.displayName),
                              trailing: currentUser.id == user.id
                                  ? const Icon(Icons.check_circle,
                                      color: Colors.green)
                                  : null,
                              onTap: currentUser.id == user.id
                                  ? null
                                  : () => userProvider.setCurrentUser(user),
                            )),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Actions
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Actions',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isSyncing ? null : _syncData,
                            icon: _isSyncing
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : const Icon(Icons.sync),
                            label:
                                Text(_isSyncing ? 'Syncing...' : 'Sync Data'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _showAboutDialog(context),
                            icon: const Icon(Icons.info),
                            label: const Text('About App'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Testing Actions
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Testing Actions',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _addSampleData,
                            icon: const Icon(Icons.add_box),
                            label: const Text('Add Sample Data'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _testEmergencyNotification,
                            icon: const Icon(Icons.emergency),
                            label: const Text('Test Emergency Notification'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _testMedicalReportNotification,
                            icon: const Icon(Icons.medical_information),
                            label:
                                const Text('Test Medical Report Notification'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _testMessageNotification,
                            icon: const Icon(Icons.message),
                            label: const Text('Test Message Notification'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _clearAllData,
                            icon: const Icon(Icons.delete_forever),
                            label: const Text('Clear All Data'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Color _getUserRoleColor(UserRole role) {
    switch (role) {
      case UserRole.nurse:
        return Colors.blue;
      case UserRole.doctor:
        return Colors.green;
    }
  }

  Future<void> _syncData() async {
    setState(() {
      _isSyncing = true;
    });

    try {
      final emergencyProvider = context.read<EmergencyCasesProvider>();
      final reportsProvider = context.read<MedicalReportsProvider>();
      final messagingProvider = context.read<MessagingProvider>();
      final syncService = context.read<SyncService>();

      // Get pending items
      final pendingEmergencyCases = emergencyProvider.pendingSyncCases;
      final pendingMedicalReports = reportsProvider.pendingSyncReports;
      final pendingMessages = messagingProvider.pendingSyncMessages;

      // Sync data
      final success = await syncService.syncAllData(
        emergencyCases: pendingEmergencyCases,
        medicalReports: pendingMedicalReports,
        messages: pendingMessages,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Data synced successfully'
                  : 'Some items failed to sync',
            ),
            backgroundColor: success ? Colors.green : Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sync failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSyncing = false;
        });
      }
    }
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Emergency Care App',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.medical_services,
        size: 48,
        color: Color(0xFF2E7D32),
      ),
      children: [
        const Text(
          'A Flutter emergency care coordination system for medical staff. '
          'Built with clean architecture, offline support, and real-time messaging.',
        ),
        const SizedBox(height: 16),
        const Text(
          'Features:',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const Text('• Emergency case management'),
        const Text('• Medical report creation'),
        const Text('• Real-time messaging'),
        const Text('• Offline data sync'),
        const Text('• Local notifications'),
      ],
    );
  }

  Future<void> _addSampleData() async {
    try {
      final emergencyProvider = context.read<EmergencyCasesProvider>();
      final reportsProvider = context.read<MedicalReportsProvider>();
      final messagingProvider = context.read<MessagingProvider>();
      final userProvider = context.read<UserProvider>();

      // Add sample emergency cases
      final sampleEmergencyCases = [
        {
          'patientName': 'John Smith',
          'emergencyType': EmergencyType.cardiacArrest,
          'location': 'Room 101, ICU',
          'description':
              'Patient experiencing cardiac arrest. Immediate attention required.',
          'createdBy': userProvider.currentUser?.name ?? 'Test Nurse',
        },
        {
          'patientName': 'Sarah Johnson',
          'emergencyType': EmergencyType.trauma,
          'location': 'Emergency Ward',
          'description':
              'Motor vehicle accident victim. Multiple injuries sustained.',
          'createdBy': userProvider.currentUser?.name ?? 'Test Nurse',
        },
        {
          'patientName': 'Michael Brown',
          'emergencyType': EmergencyType.respiratoryDistress,
          'location': 'Room 205',
          'description':
              'Patient having difficulty breathing. Oxygen saturation low.',
          'createdBy': userProvider.currentUser?.name ?? 'Test Nurse',
        },
      ];

      for (final caseData in sampleEmergencyCases) {
        final emergencyCase = EmergencyCase.create(
          patientName: caseData['patientName'] as String,
          emergencyType: caseData['emergencyType'] as EmergencyType,
          location: caseData['location'] as String,
          description: caseData['description'] as String,
          createdBy: caseData['createdBy'] as String,
        );
        await emergencyProvider.addEmergencyCase(emergencyCase);
      }

      // Add sample medical reports
      final doctors = userProvider.doctors;
      if (doctors.isNotEmpty) {
        final sampleReports = [
          {
            'patientName': 'John Smith',
            'diagnosis': 'Acute myocardial infarction',
            'vitals': {
              'bloodPressure': '140/90',
              'heartRate': 95,
              'temperature': 98.6
            },
            'doctorId': doctors.first.id,
            'doctorName': doctors.first.name,
          },
          {
            'patientName': 'Sarah Johnson',
            'diagnosis': 'Multiple trauma injuries',
            'vitals': {
              'bloodPressure': '120/80',
              'heartRate': 88,
              'temperature': 99.2
            },
            'doctorId': doctors.first.id,
            'doctorName': doctors.first.name,
          },
        ];

        for (final reportData in sampleReports) {
          final medicalReport = MedicalReport.create(
            patientName: reportData['patientName'] as String,
            diagnosis: reportData['diagnosis'] as String,
            vitals: reportData['vitals'] as Map<String, dynamic>,
            nurseId: userProvider.currentUser?.id ?? 'nurse_1',
            nurseName: userProvider.currentUser?.name ?? 'Test Nurse',
            doctorId: reportData['doctorId'] as String,
            doctorName: reportData['doctorName'] as String,
            notes: 'Sample medical report for testing purposes.',
          );
          await reportsProvider.addMedicalReport(medicalReport);
        }
      }

      // Add sample messages
      final partners = userProvider.users
          .where((user) => user.id != userProvider.currentUser?.id)
          .take(3);
      final sampleMessages = [
        'Hello! How are you doing today?',
        'I have a patient update for you.',
        'Can we discuss the emergency case?',
        'The lab results are ready.',
        'Patient is responding well to treatment.',
      ];

      for (final partner in partners) {
        for (int i = 0; i < 2; i++) {
          final message = Message.create(
            senderId: userProvider.currentUser?.id ?? 'nurse_1',
            receiverId: partner.id,
            senderName: userProvider.currentUser?.name ?? 'Test Nurse',
            receiverName: partner.name,
            content: sampleMessages[i % sampleMessages.length],
          );
          await messagingProvider.sendMessage(message);
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sample data added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding sample data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _testEmergencyNotification() async {
    try {
      final notificationService = context.read<NotificationService>();

      await notificationService.showEmergencyCaseNotification(
        patientName: 'Test Patient',
        emergencyType: 'Cardiac Arrest',
        location: 'Room 101',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Emergency notification sent!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending notification: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _testMedicalReportNotification() async {
    try {
      final notificationService = context.read<NotificationService>();

      await notificationService.showMedicalReportNotification(
        patientName: 'Test Patient',
        nurseName: 'Test Nurse',
        doctorName: 'Test Doctor',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medical report notification sent!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending notification: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _testMessageNotification() async {
    try {
      final notificationService = context.read<NotificationService>();

      await notificationService.showMessageNotification(
        senderName: 'Test Doctor',
        messageContent: 'This is a test message notification.',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Message notification sent!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending notification: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'Are you sure you want to clear all data? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final emergencyProvider = context.read<EmergencyCasesProvider>();
        final reportsProvider = context.read<MedicalReportsProvider>();
        final messagingProvider = context.read<MessagingProvider>();

        // Clear all data
        await HiveService.clearAllData();

        // Reload providers
        await emergencyProvider.loadEmergencyCases();
        await reportsProvider.loadMedicalReports();
        await messagingProvider.loadMessages();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('All data cleared successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error clearing data: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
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
    );
  }
}
