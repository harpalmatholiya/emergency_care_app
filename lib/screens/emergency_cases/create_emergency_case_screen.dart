import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/emergency_cases/providers/emergency_cases_provider.dart';
import '../../features/emergency_cases/models/emergency_case.dart';
import '../../features/messaging/providers/user_provider.dart';
import '../../services/notification_service.dart';
import '../../core/constants/app_constants.dart';

class CreateEmergencyCaseScreen extends StatefulWidget {
  const CreateEmergencyCaseScreen({super.key});

  @override
  State<CreateEmergencyCaseScreen> createState() =>
      _CreateEmergencyCaseScreenState();
}

class _CreateEmergencyCaseScreenState extends State<CreateEmergencyCaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientNameController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();

  EmergencyType? _selectedEmergencyType;
  bool _isLoading = false;

  @override
  void dispose() {
    _patientNameController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Emergency Case'),
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Emergency Type Selection
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Emergency Type *',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: EmergencyType.values.map((type) {
                          final isSelected = _selectedEmergencyType == type;
                          return FilterChip(
                            label: Text(type.displayName),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _selectedEmergencyType = selected ? type : null;
                              });
                            },
                            selectedColor:
                                _getEmergencyTypeColor(type).withOpacity(0.3),
                            checkmarkColor: _getEmergencyTypeColor(type),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Patient Name
              TextFormField(
                controller: _patientNameController,
                decoration: const InputDecoration(
                  labelText: 'Patient Name *',
                  hintText: 'Enter patient name',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter patient name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Location
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Location *',
                  hintText: 'Enter location (e.g., Room 101, Emergency Ward)',
                  prefixIcon: Icon(Icons.location_on),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter location';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description *',
                  hintText: 'Describe the emergency situation',
                  prefixIcon: Icon(Icons.description),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter description';
                  }
                  if (value.trim().length < 10) {
                    return 'Description must be at least 10 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('Creating Emergency Case...'),
                        ],
                      )
                    : const Text(
                        'Create Emergency Case',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedEmergencyType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an emergency type'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final userProvider = context.read<UserProvider>();
      final emergencyCasesProvider = context.read<EmergencyCasesProvider>();
      final notificationService = context.read<NotificationService>();

      final currentUser = userProvider.currentUser;
      if (currentUser == null) {
        throw Exception('User not found');
      }

      // Create emergency case
      final emergencyCase = EmergencyCase.create(
        patientName: _patientNameController.text.trim(),
        emergencyType: _selectedEmergencyType!,
        location: _locationController.text.trim(),
        description: _descriptionController.text.trim(),
        createdBy: currentUser.name,
      );

      // Add to provider (this will save to local storage)
      await emergencyCasesProvider.addEmergencyCase(emergencyCase);

      // Show notification
      await notificationService.showEmergencyCaseNotification(
        patientName: emergencyCase.patientName,
        emergencyType: emergencyCase.emergencyType.displayName,
        location: emergencyCase.location,
      );

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Emergency case created successfully'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate back
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating emergency case: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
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
}
