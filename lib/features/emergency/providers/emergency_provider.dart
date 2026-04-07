import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/emergency_contact_model.dart';
import '../services/emergency_service.dart';

final emergencyServiceProvider = Provider<EmergencyService>((ref) {
  return EmergencyService();
});

final emergencyProvider = FutureProvider<List<EmergencyContact>>((ref) async {
  final service = ref.watch(emergencyServiceProvider);
  return service.getContacts();
});
