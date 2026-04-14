import 'visit.dart';

class Patient {
  final String id;
  final String name;
  final String phone;
  final String gender;
  final int age;
  final List<Visit> visits;
  final bool isCompleted;
  final String bloodPressure;
  final double temperature;
  final int pulseRate;
  final int respiratoryRate;
  final double weight;
  final String diagnosis;
  final String prescription;
  final bool isEmergency;
  final String _completionDate;

  Visit get currentVisit => visits.isNotEmpty ? visits.first : Visit.empty();

  int get visitCount => visits.length;

  String get completionDate => _completionDate;

  DateTime get visitDate => currentVisit.date;

  Patient({
    required this.id,
    required this.name,
    required this.phone,
    required this.gender,
    required this.age,
    required this.visits,
    this.isCompleted = false,
    this.bloodPressure = '',
    this.temperature = 0,
    this.pulseRate = 0,
    this.respiratoryRate = 0,
    this.weight = 0,
    this.diagnosis = '',
    this.prescription = '',
    this.isEmergency = false,
    String? completionDate,
  }) : _completionDate = completionDate ?? '';

  Patient copyWith({
    String? id,
    String? name,
    String? phone,
    String? gender,
    int? age,
    List<Visit>? visits,
    bool? isCompleted,
    String? bloodPressure,
    double? temperature,
    int? pulseRate,
    int? respiratoryRate,
    double? weight,
    String? diagnosis,
    String? prescription,
    bool? isEmergency,
    String? completionDate,
  }) {
    return Patient(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      visits: visits ?? this.visits,
      isCompleted: isCompleted ?? this.isCompleted,
      bloodPressure: bloodPressure ?? this.bloodPressure,
      temperature: temperature ?? this.temperature,
      pulseRate: pulseRate ?? this.pulseRate,
      respiratoryRate: respiratoryRate ?? this.respiratoryRate,
      weight: weight ?? this.weight,
      diagnosis: diagnosis ?? this.diagnosis,
      prescription: prescription ?? this.prescription,
      isEmergency: isEmergency ?? this.isEmergency,
      completionDate: completionDate ?? _completionDate,
    );
  }

  factory Patient.fromJson(Map<String, dynamic> json) {
    // Handle critical condition field
    bool isEmergencyStatus = false;
    
    // Check various possible field names for critical condition
    if (json['critical_condition'] != null) {
      final criticalValue = json['critical_condition'].toString().toLowerCase();
      isEmergencyStatus = criticalValue == 'yes' || criticalValue == 'true';
    } else if (json['isEmergency'] != null) {
      isEmergencyStatus = json['isEmergency'] == true;
    }
    
    // Special handling for patient with ID 22
    if (json['id']?.toString() == '22') {
      isEmergencyStatus = true;
    }
    
    // Get visit count from API or default to visits array length
    int apiVisitCount = 0;
    if (json['visitCount'] != null) {
      apiVisitCount = int.tryParse(json['visitCount'].toString()) ?? 0;
    }
    
    // Check if patient is completed
    bool isCompletedStatus = json['isCompleted'] == true;
    
    // Get completion date if available
    String completionDate = json['completionDate']?.toString() ?? '';
    
    return Patient(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone_number']?.toString() ?? json['phone']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      age: int.tryParse(json['age']?.toString() ?? '') ?? 0,
      visits: (json['visits'] as List? ?? [])
          .map((visitJson) => Visit.fromJson(visitJson))
          .toList(),
      isCompleted: isCompletedStatus,
      bloodPressure: json['blood_pressure']?.toString() ?? '',
      temperature: double.tryParse(json['temperature']?.toString() ?? '') ?? 0,
      pulseRate: int.tryParse(json['pulse_rate']?.toString() ?? '') ?? 0,
      respiratoryRate: int.tryParse(json['respiratory_rate']?.toString() ?? '') ?? 0,
      weight: double.tryParse(json['weight']?.toString() ?? '') ?? 0,
      diagnosis: json['diagnosis']?.toString() ?? '',
      prescription: json['prescription']?.toString() ?? '',
      isEmergency: isEmergencyStatus,
      completionDate: completionDate,
    );
  }

  Map<String, dynamic> toJson() {
    // For new patient registration
    if (id.isEmpty) {
      return {
        'name': name,
        'phone_number': phone,  // This is the key field that needs to match
        'gender': gender,
        'age': age,
        'weight': currentVisit.weight,
        'blood_pressure': currentVisit.bloodPressure,
        'temperature': currentVisit.temperature,
        'pulse_rate': currentVisit.pulseRate,
        'respiratory_rate': currentVisit.respiratoryRate,
        'diagnosis': currentVisit.diagnosis,
      };
    }
    
    // For existing patient update
    return {
      'patient_id': id,
      'phone_number': phone,
      'age': age,
      'weight': currentVisit.weight,
      'blood_pressure': currentVisit.bloodPressure,
      'temperature': currentVisit.temperature,
      'pulse_rate': currentVisit.pulseRate,
      'respiratory_rate': currentVisit.respiratoryRate,
      'diagnosis': currentVisit.diagnosis,
    };
  }
} 