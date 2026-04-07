import '../models/emergency_contact_model.dart';

class EmergencyService {
  final List<EmergencyContact> _dummyContacts = [
    EmergencyContact(
      id: '1',
      name: 'Campus Security Office',
      role: 'Security',
      phone: '1800-123-456',
    ),
    EmergencyContact(
      id: '2',
      name: 'University Hospital',
      role: 'Medical',
      phone: '1800-987-654',
    ),
  ];

  Future<List<EmergencyContact>> getContacts() async {
    await Future.delayed(const Duration(seconds: 1));
    return _dummyContacts;
  }

  Future<void> addContact(EmergencyContact contact) async {
    await Future.delayed(const Duration(seconds: 1));
  }
}
