class EmergencyContact {
  final String id;
  final String name;
  final String role;
  final String phone;

  EmergencyContact({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
  });

  factory EmergencyContact.fromMap(Map<String, dynamic> data, String documentId) {
    return EmergencyContact(
      id: documentId,
      name: data['name'] ?? '',
      role: data['role'] ?? '',
      phone: data['phone'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'role': role,
      'phone': phone,
    };
  }
}
