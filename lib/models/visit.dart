class Visit {
  final DateTime date;
  final String bloodPressure;
  final double temperature;
  final int pulseRate;
  final int respiratoryRate;
  final double weight;
  final String diagnosis;
  final String prescription;
  final int visitNo;

  Visit({
    required this.date,
    required this.bloodPressure,
    required this.temperature,
    required this.pulseRate,
    required this.respiratoryRate,
    required this.weight,
    required this.diagnosis,
    this.prescription = '',
    this.visitNo = 0,
  });

  // Add empty constructor
  factory Visit.empty() {
    return Visit(
      date: DateTime.now(),
      bloodPressure: '',
      temperature: 0.0,
      pulseRate: 0,
      respiratoryRate: 0,
      weight: 0.0,
      diagnosis: '',
      visitNo: 0,
    );
  }

  factory Visit.fromJson(Map<String, dynamic> json) {
    return Visit(
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      bloodPressure: json['blood_pressure'] ?? json['bloodPressure'] ?? '',
      temperature: double.tryParse(json['temperature']?.toString() ?? '') ?? 0.0,
      pulseRate: int.tryParse(json['pulse_rate']?.toString() ?? '') ?? json['pulseRate'] ?? 0,
      respiratoryRate: int.tryParse(json['respiratory_rate']?.toString() ?? '') ?? json['respiratoryRate'] ?? 0,
      weight: double.tryParse(json['weight']?.toString() ?? '') ?? 0.0,
      diagnosis: json['diagnosis'] ?? '',
      prescription: json['prescription'] ?? '',
      visitNo: int.tryParse(json['visit_no']?.toString() ?? '') ?? json['visitNo'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'blood_pressure': bloodPressure,
      'temperature': temperature,
      'pulse_rate': pulseRate,
      'respiratory_rate': respiratoryRate,
      'weight': weight,
      'diagnosis': diagnosis,
      'prescription': prescription,
      'visit_no': visitNo,
    };
  }
} 