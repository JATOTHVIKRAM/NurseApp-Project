import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'patient_list_screen.dart';
import '../providers/patient_provider.dart';
import '../models/patient.dart';
import '../models/visit.dart';
import '../widgets/main_layout.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/api_service.dart';
import 'dart:async';

class PatientRegistrationScreen extends StatefulWidget {
  const PatientRegistrationScreen({super.key});

  @override
  State<PatientRegistrationScreen> createState() => _PatientRegistrationScreenState();
}

class _PatientRegistrationScreenState extends State<PatientRegistrationScreen> {
  final _scrollController = ScrollController();
  final _formKey = GlobalKey<FormState>();
  final _patientIdController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _bloodPressureController = TextEditingController();
  final _temperatureController = TextEditingController();
  final _pulseRateController = TextEditingController();
  final _respiratoryRateController = TextEditingController();
  final _diagnosisController = TextEditingController();
  String _selectedGender = 'Male';
  bool _isLoading = false;
  bool _isEmergency = false;
  int _currentStep = 0;
  bool _showMatchingPatients = false;
  Timer? _searchDebouncer;
  List<Patient> _matchingPatients = [];

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(_onPhoneNumberChanged);
    _nameController.addListener(_onNameChanged);
  }

  void _onPhoneNumberChanged() {
    final phoneNumber = _phoneController.text;
    if (phoneNumber.length >= 10) {
      final provider = context.read<PatientProvider>();
      setState(() => _isLoading = true);
      
      // Search for patients with matching phone number
      final matchingPatients = provider.getPatientsByPhone(phoneNumber);
      
      if (matchingPatients.isNotEmpty) {
        setState(() {
          _matchingPatients = matchingPatients;
          _showMatchingPatients = true;
        });
      } else {
        setState(() {
          _matchingPatients = [];
          _showMatchingPatients = false;
        });
      }
      
        setState(() => _isLoading = false);
    } else {
      setState(() {
        _matchingPatients = [];
        _showMatchingPatients = false;
      });
    }
  }

  void _onNameChanged() {
    _searchDebouncer?.cancel();
    _searchDebouncer = Timer(const Duration(milliseconds: 500), () {
      _searchMatchingPatients();
    });
  }

  Future<void> _searchMatchingPatients() async {
    if (_nameController.text.isEmpty && _phoneController.text.isEmpty) {
      context.read<PatientProvider>().clearMatchingPatients();
      return;
    }

    final provider = context.read<PatientProvider>();
    await provider.findMatchingPatients(
      name: _nameController.text,
      phone: _phoneController.text,
      gender: _selectedGender,
      age: int.tryParse(_ageController.text),
    );
  }

  void _showExistingPatientDialog(Patient patient) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.person_outline, color: Colors.blue.shade700),
            const SizedBox(width: 12),
            const Text('Existing Patient Found'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Name', patient.name),
            const SizedBox(height: 8),
            _buildInfoRow('ID', patient.id),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Last Visit',
              patient.visits.isNotEmpty ? _formatDate(patient.visits.last.date) : 'No visits',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: Colors.grey.shade700,
            ),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('START NEW VISIT'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: TextStyle(
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int? maxLines = 1,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: 14, color: Colors.grey.shade700),
        contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 12.0),
        prefixIcon: Container(
          margin: const EdgeInsets.only(left: 8, right: 8),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: Colors.blue.shade700),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.shade400),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red.shade300),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentIndex: 0,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        body: SafeArea(
          child: Column(
            children: [
              // Fixed Header Section
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                          child: Icon(
                            Icons.app_registration,
                            color: Colors.blue.shade700,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          'Patient Registration',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PatientListScreen()),
                ),
                icon: const Icon(Icons.people_alt_outlined),
                style: IconButton.styleFrom(
                            backgroundColor: Colors.blue.shade50,
                  padding: const EdgeInsets.all(8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Scrollable Form Content
              Expanded(
            child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                    child: Card(
                      elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                        padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                            _buildMatchingPatientsSection(),
                            const SizedBox(height: 16),
                            _buildEmergencyToggle(),
                            const SizedBox(height: 24),
                            Text(
                              'Basic Information',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade700,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildInputField(
                              controller: _patientIdController,
                              label: 'Patient ID (Optional)',
                              icon: Icons.badge,
                              keyboardType: TextInputType.text,
                            ),
                            const SizedBox(height: 16),
                            _buildInputField(
                              controller: _nameController,
                              label: 'Patient Name',
                              icon: Icons.person,
                              validator: (value) =>
                                  value?.isEmpty ?? true ? 'Required' : null,
                            ),
                            const SizedBox(height: 16),
                            _buildInputField(
                              controller: _phoneController,
                              label: 'Phone Number',
                              icon: Icons.phone_android,
                              keyboardType: TextInputType.phone,
                              validator: (value) =>
                                  value?.isEmpty ?? true ? 'Required' : null,
                            ),
                            const SizedBox(height: 16),
                                  Row(
                                    children: [
                                Expanded(
                                  child: _buildGenderDropdown(),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildInputField(
                                    controller: _ageController,
                                    label: 'Age',
                                    icon: Icons.cake,
                                    keyboardType: TextInputType.number,
                                    validator: (value) =>
                                        value?.isEmpty ?? true ? 'Required' : null,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Vital Signs',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade700,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildInputField(
                              controller: _weightController,
                              label: 'Weight (kg)',
                              icon: Icons.monitor_weight,
                              keyboardType: TextInputType.number,
                              validator: (value) =>
                                  value?.isEmpty ?? true ? 'Required' : null,
                            ),
                            const SizedBox(height: 16),
                            _buildInputField(
                              controller: _bloodPressureController,
                              label: 'Blood Pressure',
                              icon: Icons.favorite,
                              validator: (value) =>
                                  value?.isEmpty ?? true ? 'Required' : null,
                            ),
                            const SizedBox(height: 16),
                            _buildInputField(
                              controller: _temperatureController,
                              label: 'Temperature (°C)',
                              icon: Icons.thermostat,
                              keyboardType: TextInputType.number,
                              validator: (value) =>
                                  value?.isEmpty ?? true ? 'Required' : null,
                            ),
                            const SizedBox(height: 16),
                            _buildInputField(
                              controller: _pulseRateController,
                              label: 'Pulse Rate (bpm)',
                              icon: Icons.timeline,
                              keyboardType: TextInputType.number,
                              validator: (value) =>
                                  value?.isEmpty ?? true ? 'Required' : null,
                            ),
                            const SizedBox(height: 16),
                            _buildInputField(
                              controller: _respiratoryRateController,
                              label: 'Respiratory Rate',
                              icon: Icons.air,
                              keyboardType: TextInputType.number,
                              validator: (value) =>
                                  value?.isEmpty ?? true ? 'Required' : null,
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Medical Notes',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade700,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildInputField(
                              controller: _diagnosisController,
                              label: 'Diagnosis and Notes',
                              icon: Icons.medical_information,
                              maxLines: 4,
                              validator: (value) =>
                                  value?.isEmpty ?? true ? 'Required' : null,
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _submitForm,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  backgroundColor: Colors.blue.shade700,
                                  shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : const Text(
                                        'Register Patient',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMatchingPatientsSection() {
    if (!_showMatchingPatients || _matchingPatients.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Matching Patients',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonFormField<Patient>(
            value: null,
            decoration: InputDecoration(
              hintText: '${_matchingPatients.length} patient(s) found',
              hintStyle: TextStyle(color: Colors.blue.shade700),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: InputBorder.none,
              prefixIcon: Icon(Icons.phone_android, color: Colors.blue.shade700),
            ),
            items: _matchingPatients.map((patient) {
              return DropdownMenuItem<Patient>(
                value: patient,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      patient.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ID: ${patient.id} • ${patient.gender} • ${patient.visitCount} visits',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
              );
            }).toList(),
            onChanged: (Patient? selectedPatient) {
              if (selectedPatient != null) {
                _selectMatchingPatient(selectedPatient);
              }
            },
          ),
        ),
      ],
    );
  }

  void _selectMatchingPatient(Patient patient) {
                                      setState(() {
      _patientIdController.text = patient.id;
      _nameController.text = patient.name;
      _phoneController.text = patient.phone;
      _selectedGender = patient.gender;
      _ageController.text = patient.age.toString();
      _showMatchingPatients = false;
    });
  }

  Widget _buildEmergencyToggle() {
    return GestureDetector(
      onTap: () {
        setState(() => _isEmergency = !_isEmergency);
                                    },
                                    child: Container(
        padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
          color: _isEmergency ? Colors.red.shade50 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
            color: _isEmergency ? Colors.red.shade200 : Colors.grey.shade300,
                                        ),
                                      ),
                                      child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _isEmergency ? Colors.red.shade100 : Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.emergency,
                color: _isEmergency ? Colors.red : Colors.grey,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                  Text(
                    'Emergency Case',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _isEmergency ? Colors.red : Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 4),
                                          Text(
                    'Mark this patient as requiring immediate attention',
                                            style: TextStyle(
                                              fontSize: 12,
                      color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
            Switch(
              value: _isEmergency,
              onChanged: (value) {
                setState(() => _isEmergency = value);
              },
              activeColor: Colors.red,
                                  ),
                                ],
                              ),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return DropdownButtonFormField<String>(
                                      value: _selectedGender,
                                      decoration: InputDecoration(
                                        labelText: 'Gender',
                                        labelStyle: TextStyle(fontSize: 14, color: Colors.grey.shade700),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                                        prefixIcon: Container(
                                          margin: const EdgeInsets.only(left: 8, right: 8),
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: Colors.blue.shade50,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
          child: Icon(Icons.wc, size: 18, color: Colors.blue.shade700),
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide(color: Colors.grey.shade300),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide(color: Colors.grey.shade300),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide(color: Colors.blue.shade400),
                                        ),
                                        filled: true,
                                        fillColor: Colors.white,
                                      ),
                                      items: ['Male', 'Female', 'Other']
                                          .map((gender) => DropdownMenuItem(
                                                value: gender,
                                                child: Text(gender),
                                              ))
                                          .toList(),
                                      onChanged: (value) {
        if (value != null) {
          setState(() => _selectedGender = value);
        }
      },
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        _showSuccessNotification('Processing registration...');
        
        final patientData = {
          if (_patientIdController.text.isNotEmpty)
            'patient_id': int.parse(_patientIdController.text),
          'name': _nameController.text,
          'gender': _selectedGender,
          'phone_number': int.parse(_phoneController.text),
          'age': int.parse(_ageController.text),
          'weight': double.parse(_weightController.text),
          'blood_pressure': _bloodPressureController.text,
          'temperature': double.parse(_temperatureController.text),
          'pulse_rate': int.parse(_pulseRateController.text),
          'respiratory_rate': int.parse(_respiratoryRateController.text),
          'diagnosis': _diagnosisController.text,
          'is_emergency': _isEmergency,
        };

        _resetForm();
        
        if (mounted) {
          setState(() => _isLoading = false);
        }

        final result = await ApiService.registerPatient(patientData);
        
        if (result['status'] == 'success') {
          if (mounted) {
            _showSuccessNotification('Patient registered successfully');
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const PatientListScreen()),
            );
          }
        } else {
          if (mounted) {
            _showErrorNotification(result['message'] ?? 'Error registering patient');
          }
        }
      } catch (e) {
        if (mounted) {
          _showErrorNotification('Error: $e');
          setState(() => _isLoading = false);
        }
      }
    }
  }

  void _resetForm() {
    _patientIdController.clear();
    _nameController.clear();
    _phoneController.clear();
    _ageController.clear();
    _weightController.clear();
    _bloodPressureController.clear();
    _temperatureController.clear();
    _pulseRateController.clear();
    _respiratoryRateController.clear();
    _diagnosisController.clear();
    setState(() {
      _selectedGender = 'Male';
      _isEmergency = false;
      _currentStep = 0;
    });
  }

  void _showSuccessNotification(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Text(message),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: const EdgeInsets.all(10),
      ),
    );
  }
  
  void _showErrorNotification(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: const EdgeInsets.all(10),
        action: SnackBarAction(
          label: 'DISMISS',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _patientIdController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _bloodPressureController.dispose();
    _temperatureController.dispose();
    _pulseRateController.dispose();
    _respiratoryRateController.dispose();
    _diagnosisController.dispose();
    _searchDebouncer?.cancel();
    super.dispose();
  }
}