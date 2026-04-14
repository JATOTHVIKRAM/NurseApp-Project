import 'package:shared_preferences/shared_preferences.dart';

class IdGenerator {
  static const String _lastIdKey = 'last_patient_id';
  static const String _idPrefix = 'P';
  
  static Future<String> generatePatientId() async {
    final prefs = await SharedPreferences.getInstance();
    int lastId = prefs.getInt(_lastIdKey) ?? 0;
    int newId = lastId + 1;
    
    // Save the new ID
    await prefs.setInt(_lastIdKey, newId);
    
    // Format: P0001, P0002, etc.
    return '$_idPrefix${newId.toString().padLeft(4, '0')}';
  }
}
