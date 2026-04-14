import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/patient_provider.dart';
import '../models/visit.dart';

class VisitDetailsScreen extends StatefulWidget {
  final String patientId;
  final int visitNo;

  const VisitDetailsScreen({
    Key? key,
    required this.patientId,
    required this.visitNo,
  }) : super(key: key);

  @override
  State<VisitDetailsScreen> createState() => _VisitDetailsScreenState();
}

class _VisitDetailsScreenState extends State<VisitDetailsScreen> {
  bool _isLoading = true;
  Visit? _visit;
  String _patientName = '';

  @override
  void initState() {
    super.initState();
    _loadVisitDetails();
  }

  Future<void> _loadVisitDetails() async {
    setState(() => _isLoading = true);
    try {
      final patientProvider = Provider.of<PatientProvider>(context, listen: false);
      final patient = patientProvider.getPatientById(widget.patientId);
      
      if (patient != null) {
        _patientName = patient.name;
        
        // Find the visit with the matching visitNo
        for (var visit in patient.visits) {
          if (visit.visitNo == widget.visitNo) {
            _visit = visit;
            break;
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading visit details: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading visit details: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Visit Details'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _visit == null
              ? const Center(child: Text('Visit not found'))
              : SingleChildScrollView(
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
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Visit #${widget.visitNo}',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade100,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      DateFormat('dd MMM yyyy').format(_visit!.date),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue.shade800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Patient: $_patientName (ID: ${widget.patientId})',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                              const Divider(height: 24),
                              _buildInfoRow('Blood Pressure', _visit!.bloodPressure.isEmpty ? 'Not recorded' : _visit!.bloodPressure),
                              _buildInfoRow('Temperature', _visit!.temperature <= 0 ? 'Not recorded' : '${_visit!.temperature}°C'),
                              _buildInfoRow('Pulse Rate', _visit!.pulseRate <= 0 ? 'Not recorded' : '${_visit!.pulseRate} bpm'),
                              _buildInfoRow('Respiratory Rate', _visit!.respiratoryRate <= 0 ? 'Not recorded' : '${_visit!.respiratoryRate} /min'),
                              _buildInfoRow('Weight', _visit!.weight <= 0 ? 'Not recorded' : '${_visit!.weight} kg'),
                              const SizedBox(height: 16),
                              const Text(
                                'Diagnosis',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Text(
                                  _visit!.diagnosis.isEmpty ? 'No diagnosis recorded' : _visit!.diagnosis,
                                  style: TextStyle(
                                    height: 1.5,
                                  ),
                                ),
                              ),
                              if (_visit!.prescription.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                const Text(
                                  'Prescription',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.blue.shade200),
                                  ),
                                  child: Text(
                                    _visit!.prescription,
                                    style: TextStyle(
                                      height: 1.5,
                                      color: Colors.blue.shade900,
                                    ),
                                  ),
                                ),
                              ],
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
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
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
} 