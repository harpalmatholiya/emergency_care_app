import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/medical_reports/providers/medical_reports_provider.dart';
import '../../features/medical_reports/models/medical_report.dart';
import '../../features/messaging/providers/user_provider.dart';
import '../../services/notification_service.dart';

class CreateMedicalReportScreen extends StatefulWidget {
  final String? patientName;
  final String? emergencyCaseId;

  const CreateMedicalReportScreen({
    super.key,
    this.patientName,
    this.emergencyCaseId,
  });

  @override
  State<CreateMedicalReportScreen> createState() =>
      _CreateMedicalReportScreenState();
}

class _CreateMedicalReportScreenState extends State<CreateMedicalReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientNameController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _notesController = TextEditingController();

  final _bloodPressureController = TextEditingController();
  final _heartRateController = TextEditingController();
  final _temperatureController = TextEditingController();
  final _oxygenSaturationController = TextEditingController();

  String? _selectedDoctorId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.patientName != null) {
      _patientNameController.text = widget.patientName!;
    }
  }

  @override
  void dispose() {
    _patientNameController.dispose();
    _diagnosisController.dispose();
    _notesController.dispose();
    _bloodPressureController.dispose();
    _heartRateController.dispose();
    _temperatureController.dispose();
    _oxygenSaturationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Medical Report'),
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
              // Patient Information
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Patient Information',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 16),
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Doctor Selection
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Doctor',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 16),
                      Consumer<UserProvider>(
                        builder: (context, userProvider, child) {
                          return DropdownButtonFormField<String>(
                            value: _selectedDoctorId,
                            decoration: const InputDecoration(
                              labelText: 'Doctor *',
                              prefixIcon: Icon(Icons.medical_services),
                            ),
                            items: userProvider.doctors.map((doctor) {
                              return DropdownMenuItem<String>(
                                value: doctor.id,
                                child: Text(doctor.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedDoctorId = value;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please select a doctor';
                              }
                              return null;
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Medical Information
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Medical Information',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _diagnosisController,
                        decoration: const InputDecoration(
                          labelText: 'Diagnosis *',
                          hintText: 'Enter diagnosis',
                          prefixIcon: Icon(Icons.medical_information),
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter diagnosis';
                          }
                          if (value.trim().length < 5) {
                            return 'Diagnosis must be at least 5 characters';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Vital Signs
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vital Signs',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _bloodPressureController,
                              decoration: const InputDecoration(
                                labelText: 'Blood Pressure',
                                hintText: '120/80',
                                prefixIcon: Icon(Icons.favorite),
                              ),
                              keyboardType: TextInputType.text,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _heartRateController,
                              decoration: const InputDecoration(
                                labelText: 'Heart Rate',
                                hintText: '72',
                                prefixIcon: Icon(Icons.favorite_border),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _temperatureController,
                              decoration: const InputDecoration(
                                labelText: 'Temperature',
                                hintText: '98.6°F',
                                prefixIcon: Icon(Icons.thermostat),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _oxygenSaturationController,
                              decoration: const InputDecoration(
                                labelText: 'O₂ Saturation',
                                hintText: '98%',
                                prefixIcon: Icon(Icons.air),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Additional Notes
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Additional Notes',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notes',
                          hintText:
                              'Any additional observations or recommendations',
                          prefixIcon: Icon(Icons.note),
                          alignLabelWithHint: true,
                        ),
                        maxLines: 4,
                      ),
                    ],
                  ),
                ),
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
                          Text('Creating Medical Report...'),
                        ],
                      )
                    : const Text(
                        'Create Medical Report',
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

    setState(() {
      _isLoading = true;
    });

    try {
      final userProvider = context.read<UserProvider>();
      final medicalReportsProvider = context.read<MedicalReportsProvider>();
      final notificationService = context.read<NotificationService>();

      final currentUser = userProvider.currentUser;
      if (currentUser == null) {
        throw Exception('User not found');
      }

      final selectedDoctor = userProvider.getUserById(_selectedDoctorId!);
      if (selectedDoctor == null) {
        throw Exception('Selected doctor not found');
      }

      // Prepare vitals data
      final vitals = <String, dynamic>{};
      if (_bloodPressureController.text.trim().isNotEmpty) {
        vitals['bloodPressure'] = _bloodPressureController.text.trim();
      }
      if (_heartRateController.text.trim().isNotEmpty) {
        vitals['heartRate'] =
            int.tryParse(_heartRateController.text.trim()) ?? 0;
      }
      if (_temperatureController.text.trim().isNotEmpty) {
        vitals['temperature'] =
            double.tryParse(_temperatureController.text.trim()) ?? 0.0;
      }
      if (_oxygenSaturationController.text.trim().isNotEmpty) {
        vitals['oxygenSaturation'] =
            int.tryParse(_oxygenSaturationController.text.trim()) ?? 0;
      }

      // Create medical report
      final medicalReport = MedicalReport.create(
        patientName: _patientNameController.text.trim(),
        diagnosis: _diagnosisController.text.trim(),
        vitals: vitals,
        nurseId: currentUser.id,
        nurseName: currentUser.name,
        doctorId: selectedDoctor.id,
        doctorName: selectedDoctor.name,
        notes: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
      );

      // Add to provider (this will save to local storage)
      await medicalReportsProvider.addMedicalReport(medicalReport);

      // Show notification
      await notificationService.showMedicalReportNotification(
        patientName: medicalReport.patientName,
        nurseName: medicalReport.nurseName,
        doctorName: medicalReport.doctorName,
      );

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medical report created successfully'),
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
            content: Text('Error creating medical report: $e'),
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
}
