import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/patient.dart';
import '../models/visit.dart';
import '../providers/patient_provider.dart';

class PatientDetailsScreen extends StatefulWidget {
  final Patient patient;
  
  const PatientDetailsScreen({
    super.key,
    required this.patient,
  });

  @override
  State<PatientDetailsScreen> createState() => _PatientDetailsScreenState();
}

class _PatientDetailsScreenState extends State<PatientDetailsScreen> {
  final _bloodPressureController = TextEditingController();
  final _temperatureController = TextEditingController();
  final _pulseRateController = TextEditingController();
  final _respiratoryRateController = TextEditingController();
  final _weightController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _prescriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _bloodPressureController.text = widget.patient.bloodPressure;
    _temperatureController.text = widget.patient.temperature.toString();
    _pulseRateController.text = widget.patient.pulseRate.toString();
    _respiratoryRateController.text = widget.patient.respiratoryRate.toString();
    _weightController.text = widget.patient.weight.toString();
    _diagnosisController.text = widget.patient.diagnosis;
    _prescriptionController.text = widget.patient.prescription;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(widget.patient.name),
            if (widget.patient.isEmergency)
              Container(
                margin: const EdgeInsets.only(left: 8),
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
        actions: [
          // Emergency toggle button
          IconButton(
            icon: Icon(
              widget.patient.isEmergency ? Icons.emergency : Icons.emergency_outlined,
              color: widget.patient.isEmergency ? Colors.red : null,
            ),
            onPressed: () {
              if (widget.patient.isEmergency) {
                // Show confirmation dialog when removing emergency status
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Remove Emergency Status'),
                    content: Text('Are you sure you want to remove emergency status for ${widget.patient.name}?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          final patientProvider = Provider.of<PatientProvider>(context, listen: false);
                          final updatedPatient = widget.patient.copyWith(
                            isEmergency: false,
                          );
                          patientProvider.updatePatient(updatedPatient);
                          setState(() {});
                          Navigator.pop(context);
                        },
                        style: TextButton.styleFrom(foregroundColor: Colors.red),
                        child: const Text('Remove'),
                      ),
                    ],
                  ),
                );
              } else {
                // Directly enable emergency status
                final patientProvider = Provider.of<PatientProvider>(context, listen: false);
                final updatedPatient = widget.patient.copyWith(
                  isEmergency: true,
                );
                patientProvider.updatePatient(updatedPatient);
                setState(() {});
              }
            },
            tooltip: 'Toggle Emergency Status',
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Edit Patient Details'),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: _bloodPressureController,
                          decoration: const InputDecoration(labelText: 'Blood Pressure'),
                        ),
                        TextFormField(
                          controller: _temperatureController,
                          decoration: const InputDecoration(labelText: 'Temperature'),
                          keyboardType: TextInputType.number,
                        ),
                        TextFormField(
                          controller: _pulseRateController,
                          decoration: const InputDecoration(labelText: 'Pulse Rate'),
                          keyboardType: TextInputType.number,
                        ),
                        TextFormField(
                          controller: _respiratoryRateController,
                          decoration: const InputDecoration(labelText: 'Respiratory Rate'),
                          keyboardType: TextInputType.number,
                        ),
                        TextFormField(
                          controller: _weightController,
                          decoration: const InputDecoration(labelText: 'Weight'),
                          keyboardType: TextInputType.number,
                        ),
                        TextFormField(
                          controller: _diagnosisController,
                          decoration: const InputDecoration(labelText: 'Diagnosis'),
                        ),
                        TextFormField(
                          controller: _prescriptionController,
                          decoration: const InputDecoration(labelText: 'Prescription'),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {});
                        Navigator.pop(context);
                      },
                      child: const Text('Save'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: Colors.blue.shade100,
                              child: Text(
                                widget.patient.name[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                            ),
                            if (widget.patient.isEmergency)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    widget.patient.name,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (widget.patient.isEmergency)
                                    Container(
                                      margin: const EdgeInsets.only(left: 8),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade50,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.red),
                                      ),
                                      child: const Text(
                                        'Emergency',
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('Age: ${widget.patient.age}'),
                              Text('Gender: ${widget.patient.gender}'),
                              Text('Phone: ${widget.patient.phone}'),
                              Text('Total Visits: ${widget.patient.visitCount}'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            _buildVitalsSection(),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Medical History',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...widget.patient.visits.map((visit) => _buildHistoryItem(
                      _formatDate(visit.date),
                      visit,
                    )).toList().reversed,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(String date, Visit visit) {
    return InkWell(
      onTap: () {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Visit Details - $date'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDialogInfoRow('Blood Pressure', visit.bloodPressure),
                const SizedBox(height: 8),
                _buildDialogInfoRow('Temperature', '${visit.temperature}°C'),
                const SizedBox(height: 8),
                _buildDialogInfoRow('Pulse Rate', '${visit.pulseRate} bpm'),
                const SizedBox(height: 8),
                _buildDialogInfoRow('Respiratory Rate', '${visit.respiratoryRate} /min'),
                const SizedBox(height: 8),
                _buildDialogInfoRow('Weight', '${visit.weight} kg'),
                const SizedBox(height: 8),
                _buildDialogInfoRow('Diagnosis', visit.diagnosis),
                if (visit.prescription.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildDialogInfoRow('Prescription', visit.prescription),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      date,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Diagnosis: ${visit.diagnosis}'),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDialogInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: Text(value),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  void dispose() {
    _bloodPressureController.dispose();
    _temperatureController.dispose();
    _pulseRateController.dispose();
    _respiratoryRateController.dispose();
    _weightController.dispose();
    _diagnosisController.dispose();
    _prescriptionController.dispose();
    super.dispose();
  }

  Widget _buildVitalCard(String label, String value, Color color) {
    return Container(
      width: 110,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: color,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildVitalsSection() {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.favorite, size: 18, color: Colors.red),
                const SizedBox(width: 8),
                Text(
                  'Vitals',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (widget.patient.bloodPressure.isNotEmpty)
                  _buildVitalCard(
                    'Blood Pressure',
                    widget.patient.bloodPressure,
                    Colors.red.shade400,
                  ),
                if (widget.patient.temperature > 0)
                  _buildVitalCard(
                    'Temperature',
                    '${widget.patient.temperature}°C',
                    Colors.orange.shade400,
                  ),
                if (widget.patient.pulseRate > 0)
                  _buildVitalCard(
                    'Pulse Rate',
                    '${widget.patient.pulseRate} bpm',
                    Colors.blue.shade400,
                  ),
                if (widget.patient.respiratoryRate > 0)
                  _buildVitalCard(
                    'Respiratory Rate',
                    '${widget.patient.respiratoryRate} bpm',
                    Colors.green.shade400,
                  ),
                if (widget.patient.weight > 0)
                  _buildVitalCard(
                    'Weight',
                    '${widget.patient.weight} kg',
                    Colors.purple.shade400,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
} 