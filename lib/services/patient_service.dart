import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/patient.dart';
import '../models/visit.dart';
import 'api_service.dart';
import 'package:flutter/foundation.dart';

class PatientResult {
  final List<Patient> patients;
  final int totalPatients;
  final int completedPatients;

  PatientResult({
    required this.patients,
    required this.totalPatients,
    required this.completedPatients,
  });
}

class PatientService {
  Future<PatientResult> getPatients({String? query}) async {
    try {
      final response = await ApiService.getAllPatients(query: query);
      
      if (response['status'] == 'success') {
        final patientsList = response['data'] as List;
        debugPrint('Patients count: ${patientsList.length}');
        
        // Get stats from response or default to counts
        final stats = response['stats'] as Map<String, dynamic>? ?? {};
        final totalPatients = stats['total_patients'] as int? ?? patientsList.length;
        final completedPatients = stats['completed_patients'] as int? ?? 0;
        
        final List<Patient> parsedPatients = [];
        
        for (var patientJson in patientsList) {
          try {
            final Map<String, dynamic> patientData = Map<String, dynamic>.from(patientJson);
            
            // Get all visits for this patient
            final visitsResponse = await ApiService.getPatientVisits(patientData['id'].toString());
            List<Visit> visits = [];
            
            if (visitsResponse['status'] == 'success' && visitsResponse['data'] is List) {
              final visitsList = visitsResponse['data'] as List;
              visits = visitsList.map((visitJson) => Visit.fromJson(visitJson)).toList();
              
              // Check if all_visit_dates is included in the response
              if (visitsResponse['all_visit_dates'] is List) {
                final allDates = visitsResponse['all_visit_dates'] as List;
                
                // If we have more dates than visits, create placeholder visits for the missing dates
                if (allDates.length > visits.length) {
                  // Create a set of existing visit dates
                  final existingDates = <String>{};
                  for (var visit in visits) {
                    existingDates.add(visit.date.toIso8601String().split('T')[0]);
                  }
                  
                  // Add placeholder visits for dates not already included
                  for (var dateStr in allDates) {
                    final date = DateTime.tryParse(dateStr);
                    if (date != null) {
                      final dateOnly = date.toIso8601String().split('T')[0];
                      if (!existingDates.contains(dateOnly)) {
                        visits.add(Visit(
                          date: date,
                          bloodPressure: '',
                          temperature: 0.0,
                          pulseRate: 0,
                          respiratoryRate: 0,
                          weight: 0.0,
                          diagnosis: 'Visit record',
                        ));
                        existingDates.add(dateOnly);
                      }
                    }
                  }
                  
                  // Sort visits by date (most recent first)
                  visits.sort((a, b) => b.date.compareTo(a.date));
                }
              }
              
              // Make sure we use the actual number of visits returned from the backend
              patientData['visitCount'] = visits.length;
            }
            
            if (visits.isEmpty) {
              // If no visits found, create a visit from the current patient data
              final visit = Visit(
                date: DateTime.tryParse(patientData['visited_at']?.toString() ?? '') ?? DateTime.now(),
                bloodPressure: patientData['blood_pressure']?.toString() ?? '',
                temperature: double.tryParse(patientData['temperature']?.toString() ?? '') ?? 0.0,
                pulseRate: int.tryParse(patientData['pulse_rate']?.toString() ?? '') ?? 0,
                respiratoryRate: int.tryParse(patientData['respiratory_rate']?.toString() ?? '') ?? 0,
                weight: double.tryParse(patientData['weight']?.toString() ?? '') ?? 0.0,
                diagnosis: patientData['diagnosis']?.toString() ?? '',
                prescription: patientData['prescription']?.toString() ?? '',
              );
              visits = [visit];
            }
            
            // Add visits to patient data
            patientData['visits'] = visits.map((v) => v.toJson()).toList();
            
            // Create patient with properly formatted data
            final patient = Patient.fromJson(patientData);
            parsedPatients.add(patient);
            
          } catch (e) {
            debugPrint('Error parsing patient data: $e');
            debugPrint('Problematic patient data: $patientJson');
          }
        }
        
        debugPrint('Parsed Stats: $completedPatients/$totalPatients completed patients');
        
        return PatientResult(
          patients: parsedPatients,
          totalPatients: totalPatients,
          completedPatients: completedPatients,
        );
      } else {
        debugPrint('API Error: ${response['message']}');
        throw Exception(response['message'] ?? 'Failed to load patients');
      }
    } catch (e) {
      debugPrint('Error getting patients: $e');
      rethrow;
    }
  }
  
  Future<void> addPatient(Patient patient) async {
    try {
      final response = await ApiService.registerPatient(patient.toJson());
      
      if (response['status'] != 'success') {
        throw Exception(response['message'] ?? 'Failed to add patient');
      }
    } catch (e) {
      debugPrint('Error in addPatient: $e');
      rethrow;
    }
  }
  
  Future<void> updatePatient(Patient patient) async {
    try {
      final response = await ApiService.registerPatient(patient.toJson());
      
      if (response['status'] != 'success') {
        throw Exception(response['message'] ?? 'Failed to update patient');
      }
    } catch (e) {
      debugPrint('Error in updatePatient: $e');
      rethrow;
    }
  }
  
  Future<void> deletePatient(String id) async {
    throw UnimplementedError('Delete patient functionality not available');
  }
} 