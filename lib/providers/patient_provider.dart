import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/patient.dart';
import '../services/patient_service.dart';
import '../services/api_service.dart';
import '../services/websocket_service.dart';

class PatientProvider with ChangeNotifier {
  final List<Patient> _patients = [];
  List<Patient> _filteredPatients = [];
  final PatientService _patientService = PatientService();
  WebSocketService? _webSocketService;
  bool _isLoading = false;
  StreamSubscription? _notificationSubscription;
  StreamSubscription? _pollingSubscription;
  int _totalPatients = 0;
  int _completedPatients = 0;
  int _todayCompletedPatients = 0;
  int _todayRegisteredPatients = 0;
  
  // Polling interval in seconds
  static const int _pollingIntervalSeconds = 30;

  List<Patient> get patients => _patients;
  List<Patient> get filteredPatients => _filteredPatients;
  bool get isLoading => _isLoading;
  int get totalPatients => _totalPatients;
  int get completedPatients => _completedPatients;
  int get todayCompletedPatients => _todayCompletedPatients;
  int get todayRegisteredPatients => _todayRegisteredPatients;
  
  List<Patient> _matchingPatients = [];
  List<Patient> get matchingPatients => _matchingPatients;

  PatientProvider({WebSocketService? webSocketService}) {
    _webSocketService = webSocketService;
    _setupWebSocketListener();
    _setupPolling();
  }
  
  void _setupWebSocketListener() {
    if (_webSocketService != null) {
      _notificationSubscription = _webSocketService!.notificationStream.listen(_handleNotification);
    }
  }
  
  void _setupPolling() {
    // Set up a timer to periodically check for updates
    _pollingSubscription = Stream.periodic(
      Duration(seconds: _pollingIntervalSeconds)
    ).listen((_) {
      // Only poll if not currently loading data
      if (!_isLoading) {
        _pollForUpdates();
      }
    });
  }
  
  Future<void> _pollForUpdates() async {
    try {
      // Get fresh data without setting loading state
      final result = await _patientService.getPatients();
      
      bool hasChanges = false;
      
      // Check if total or completed count has changed
      if (result.totalPatients != _totalPatients || 
          result.completedPatients != _completedPatients) {
        hasChanges = true;
      }
      
      // Check if any patient's completion status has changed
      if (!hasChanges && result.patients.length == _patients.length) {
        for (int i = 0; i < result.patients.length; i++) {
          final newPatient = result.patients[i];
          final oldPatient = _patients.firstWhere(
            (p) => p.id == newPatient.id, 
            orElse: () => Patient(
              id: '', name: '', phone: '', gender: '', age: 0, visits: []
            )
          );
          
          if (oldPatient.id.isNotEmpty && 
              (oldPatient.isCompleted != newPatient.isCompleted || 
               oldPatient.completionDate != newPatient.completionDate)) {
            hasChanges = true;
            break;
          }
        }
      } else if (!hasChanges && result.patients.length != _patients.length) {
        hasChanges = true;
      }
      
      // Update state if changes detected
      if (hasChanges) {
        debugPrint('Patient updates detected during polling - refreshing data');
        
        // Update patients list
        _patients.clear();
        _patients.addAll(result.patients);
        
        // Update filtered list while preserving current filter
        _updateFilteredPatients();
        
        // Update stats
        _totalPatients = result.totalPatients;
        _completedPatients = result.completedPatients;
        _calculateTodayCompletedPatients();
        
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error during polling: $e');
    }
  }

  void _handleNotification(Map<String, dynamic> notification) {
    debugPrint('Handling notification: ${notification["type"]}');
    
    if (notification["type"] == "patient_registered") {
      // Reload patients when a new patient is registered
      debugPrint('New patient registered. Reloading patient list...');
      loadPatients();
    }
  }
  
  void _updateFilteredPatients() {
    // Preserve current filtering when updating data
    if (_filteredPatients.length == _patients.length) {
      _filteredPatients = List.from(_patients);
    } else {
      final ids = _filteredPatients.map((p) => p.id).toSet();
      _filteredPatients = _patients.where((p) => ids.contains(p.id)).toList();
    }
  }

  Future<void> loadPatients({String? query}) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final result = await _patientService.getPatients(query: query);
      
      // Update patients list
      _patients.clear();
      _patients.addAll(result.patients);
      _filteredPatients = List.from(_patients);
      
      // Update stats
      _totalPatients = result.totalPatients;
      _completedPatients = result.completedPatients;
      
      // Calculate today's completed patients
      _calculateTodayCompletedPatients();
      
      // Debug log patient order
      if (_patients.isNotEmpty) {
        debugPrint('Patient list order:');
        for (var i = 0; i < _patients.length; i++) {
          final patient = _patients[i];
          debugPrint('  #${i+1}: ID=${patient.id}, Name=${patient.name}, Visited=${patient.visitDate}, Completed=${patient.isCompleted}, CompletionDate=${patient.completionDate}');
        }
      }
      
      // Debug log patient visits
      for (var patient in _patients) {
        debugPrint('Patient ${patient.id} (${patient.name}) has ${patient.visitCount} visits and ${patient.visits.length} visit details');
        if (patient.visits.isNotEmpty) {
          for (var i = 0; i < patient.visits.length; i++) {
            debugPrint('  Visit #${i+1}: ${patient.visits[i].date.toString()}');
          }
        }
      }
      
      debugPrint('Loaded stats: $completedPatients/$totalPatients completed patients');
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading patients: $e');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> addPatient(Patient newPatient) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await _patientService.addPatient(newPatient);
      await loadPatients(); // Reload patients after adding
    } catch (e) {
      debugPrint('Error adding patient: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updatePatient(Patient patient) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await _patientService.updatePatient(patient);
      await loadPatients(); // Reload patients after updating
    } catch (e) {
      debugPrint('Error updating patient: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deletePatient(String id) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await _patientService.deletePatient(id);
      await loadPatients(); // Reload patients after deleting
    } catch (e) {
      debugPrint('Error deleting patient: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void searchPatients(String query) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      if (query.isEmpty) {
        _filteredPatients = _patients;
      } else {
        // For API search, still use the existing endpoint
        final apiResult = await _patientService.getPatients(query: query);
        
        // Local search for additional matching criteria
        final normalizedQuery = query.toLowerCase().trim();
        final localResults = _patients.where((patient) {
          // Check all patient details for matches
          return patient.id.toLowerCase().contains(normalizedQuery) ||
                 patient.name.toLowerCase().contains(normalizedQuery) ||
                 patient.phone.toLowerCase().contains(normalizedQuery) ||
                 patient.gender.toLowerCase().contains(normalizedQuery) ||
                 patient.age.toString().contains(normalizedQuery) ||
                 patient.bloodPressure.toLowerCase().contains(normalizedQuery) ||
                 patient.temperature.toString().contains(normalizedQuery) ||
                 patient.pulseRate.toString().contains(normalizedQuery) ||
                 patient.respiratoryRate.toString().contains(normalizedQuery) ||
                 patient.weight.toString().contains(normalizedQuery) ||
                 patient.diagnosis.toLowerCase().contains(normalizedQuery) ||
                 patient.prescription.toLowerCase().contains(normalizedQuery) ||
                 patient.visitCount.toString().contains(normalizedQuery);
        }).toList();
        
        // Merge results, removing duplicates by ID
        final Map<String, Patient> mergedResults = {};
        
        // Add API results first
        for (final patient in apiResult.patients) {
          mergedResults[patient.id] = patient;
        }
        
        // Add local results that aren't already included
        for (final patient in localResults) {
          if (!mergedResults.containsKey(patient.id)) {
            mergedResults[patient.id] = patient;
          }
        }
        
        _filteredPatients = mergedResults.values.toList();
      }
    } catch (e) {
      debugPrint('Error searching patients: $e');
      
      // Fallback to local search only if API fails
      if (query.isNotEmpty) {
        final normalizedQuery = query.toLowerCase().trim();
        _filteredPatients = _patients.where((patient) {
          return patient.id.toLowerCase().contains(normalizedQuery) ||
                 patient.name.toLowerCase().contains(normalizedQuery) ||
                 patient.phone.toLowerCase().contains(normalizedQuery) ||
                 patient.gender.toLowerCase().contains(normalizedQuery) ||
                 patient.age.toString().contains(normalizedQuery) ||
                 patient.bloodPressure.toLowerCase().contains(normalizedQuery) ||
                 patient.temperature.toString().contains(normalizedQuery) ||
                 patient.pulseRate.toString().contains(normalizedQuery) ||
                 patient.respiratoryRate.toString().contains(normalizedQuery) ||
                 patient.weight.toString().contains(normalizedQuery) ||
                 patient.diagnosis.toLowerCase().contains(normalizedQuery) ||
                 patient.prescription.toLowerCase().contains(normalizedQuery) ||
                 patient.visitCount.toString().contains(normalizedQuery);
        }).toList();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void filterPatientsByDate(String filter) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (filter) {
      case 'All':
        _filteredPatients = List.from(_patients);
        break;
      case 'Today':
        _filteredPatients = _patients.where((patient) {
          final visitDate = patient.visitDate;
          return visitDate.year == today.year &&
              visitDate.month == today.month &&
              visitDate.day == today.day;
        }).toList();
        break;
      case 'Today Completed':
        _filteredPatients = _patients.where((patient) {
          final visitDate = patient.visitDate;
          if (visitDate.year == today.year &&
              visitDate.month == today.month &&
              visitDate.day == today.day) {
            if (patient.isCompleted && patient.completionDate.isNotEmpty) {
              try {
                final completionDate = DateTime.parse(patient.completionDate);
                return completionDate.year == today.year &&
                    completionDate.month == today.month &&
                    completionDate.day == today.day;
              } catch (e) {
                return false;
              }
            }
          }
          return false;
        }).toList();
        break;
      case 'Today Pending':
        _filteredPatients = _patients.where((patient) {
          final visitDate = patient.visitDate;
          if (visitDate.year == today.year &&
              visitDate.month == today.month &&
              visitDate.day == today.day) {
            if (!patient.isCompleted) {
              return true;
            }
            if (patient.completionDate.isNotEmpty) {
              try {
                final completionDate = DateTime.parse(patient.completionDate);
                return completionDate.year != today.year ||
                    completionDate.month != today.month ||
                    completionDate.day != today.day;
              } catch (e) {
                return true;
              }
            }
          }
          return false;
        }).toList();
        break;
    }
    notifyListeners();
  }

  Patient? getPatientById(String id) {
    return _patients.firstWhere((patient) => patient.id == id);
  }

  List<Patient> getPatientsByPhone(String phone) {
    return _patients.where((patient) => patient.phone == phone).toList();
  }
  
  void _calculateTodayCompletedPatients() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _todayCompletedPatients = 0;
    _todayRegisteredPatients = 0;
    
    for (var patient in _patients) {
      // Count registered today
      if (patient.visitDate.year == today.year &&
          patient.visitDate.month == today.month &&
          patient.visitDate.day == today.day) {
        _todayRegisteredPatients++;
        
        // Count completed today
        if (patient.isCompleted && patient.completionDate.isNotEmpty) {
          try {
            final completionDate = DateTime.parse(patient.completionDate);
            if (completionDate.year == today.year &&
                completionDate.month == today.month &&
                completionDate.day == today.day) {
              _todayCompletedPatients++;
            }
          } catch (e) {
            debugPrint('Error parsing completion date for patient ${patient.id}: $e');
          }
        }
      }
    }
    
    debugPrint('Today\'s stats:');
    debugPrint('  Registered: $_todayRegisteredPatients');
    debugPrint('  Completed: $_todayCompletedPatients');
    debugPrint('  Pending: ${_todayRegisteredPatients - _todayCompletedPatients}');
  }
  
  Future<void> markPatientCompleted(String patientId, {String? completionDate}) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final requestData = {
        'patient_id': patientId,
      };
      
      if (completionDate != null) {
        requestData['completion_date'] = completionDate;
      }
      
      final response = await ApiService.markPatientCompleted(requestData);
      if (response['status'] == 'success') {
        // Update local patient status
        final index = _patients.indexWhere((p) => p.id == patientId);
        if (index != -1) {
          // Get the current completion date (either the provided one or current date)
          final currentDate = completionDate ?? DateTime.now().toIso8601String();
          
          // Create a new patient object with isCompleted set to true
          final updatedPatient = _patients[index].copyWith(
            isCompleted: true,
            completionDate: currentDate,
          );
          _patients[index] = updatedPatient;
          
          // Update counts
          _completedPatients++;
          
          // Update filtered list if needed
          final filteredIndex = _filteredPatients.indexWhere((p) => p.id == patientId);
          if (filteredIndex != -1) {
            _filteredPatients[filteredIndex] = updatedPatient;
          }
        }
      }
    } catch (e) {
      debugPrint('Error marking patient as completed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> unmarkPatientCompleted(String patientId) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await ApiService.unmarkPatientCompleted(patientId);
      if (response['status'] == 'success') {
        // Update local patient status
        final index = _patients.indexWhere((p) => p.id == patientId);
        if (index != -1) {
          // Create a new patient object with isCompleted set to false
          final updatedPatient = _patients[index].copyWith(isCompleted: false);
          _patients[index] = updatedPatient;
          
          // Update counts
          if (_completedPatients > 0) {
            _completedPatients--;
          }
          
          // Update filtered list if needed
          final filteredIndex = _filteredPatients.indexWhere((p) => p.id == patientId);
          if (filteredIndex != -1) {
            _filteredPatients[filteredIndex] = updatedPatient;
          }
        }
      }
    } catch (e) {
      debugPrint('Error unmarking patient as completed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<List<Patient>> findMatchingPatients({
    required String name,
    required String phone,
    String? gender,
    int? age,
  }) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      // First check local patients
      _matchingPatients = _patients.where((patient) {
        bool nameMatch = patient.name.toLowerCase().contains(name.toLowerCase());
        bool phoneMatch = patient.phone.contains(phone);
        bool genderMatch = gender == null || patient.gender.toLowerCase() == gender.toLowerCase();
        bool ageMatch = age == null || patient.age == age;
        
        return nameMatch && phoneMatch && genderMatch && ageMatch;
      }).toList();
      
      // If no local matches, try API search
      if (_matchingPatients.isEmpty) {
        final apiResult = await _patientService.getPatients(query: name);
        _matchingPatients = apiResult.patients.where((patient) {
          bool nameMatch = patient.name.toLowerCase().contains(name.toLowerCase());
          bool phoneMatch = patient.phone.contains(phone);
          bool genderMatch = gender == null || patient.gender.toLowerCase() == gender.toLowerCase();
          bool ageMatch = age == null || patient.age == age;
          
          return nameMatch && phoneMatch && genderMatch && ageMatch;
        }).toList();
      }
      
      return _matchingPatients;
    } catch (e) {
      debugPrint('Error finding matching patients: $e');
      return [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearMatchingPatients() {
    _matchingPatients = [];
    notifyListeners();
  }
  
  @override
  void dispose() {
    _notificationSubscription?.cancel();
    _pollingSubscription?.cancel();
    super.dispose();
  }
} 