/// Contact person item returned by GET /api/v1/contact/info.
class TeamContact {
  final String name;
  final String role;
  final String phone;
  final String whatsappUrl;

  const TeamContact({
    required this.name,
    required this.role,
    required this.phone,
    required this.whatsappUrl,
  });

  factory TeamContact.fromJson(Map<String, dynamic> json) {
    return TeamContact(
      name: json['name']?.toString().trim() ?? '',
      role: json['role']?.toString().trim() ?? '',
      phone: json['phone']?.toString().trim() ?? '',
      whatsappUrl: json['whatsapp_url']?.toString().trim() ?? '',
    );
  }
}

/// Office contact details parsed strictly from GET /api/v1/contact/info.
class ContactInfo {
  final String siteName;
  final String address;
  final String addressLine2;
  final String phone;
  final String email;
  final String openingTime;
  final String closingTime;
  final String workingDays;
  final List<TeamContact> contacts;

  const ContactInfo({
    required this.siteName,
    required this.address,
    required this.addressLine2,
    required this.phone,
    required this.email,
    required this.openingTime,
    required this.closingTime,
    required this.workingDays,
    required this.contacts,
  });

  factory ContactInfo.fromJson(Map<String, dynamic> json) {
    final rawContacts = json['contacts'];
    final contactsList = rawContacts is List
        ? rawContacts
            .whereType<Map<String, dynamic>>()
            .map(TeamContact.fromJson)
            .toList()
        : <TeamContact>[];

    return ContactInfo(
      siteName: json['site_name']?.toString().trim() ?? '',
      address: json['address']?.toString().trim() ?? '',
      addressLine2: json['address_line_2']?.toString().trim() ?? '',
      phone: json['phone']?.toString().trim() ?? '',
      email: json['email']?.toString().trim() ?? '',
      openingTime: json['opening_time']?.toString().trim() ?? '',
      closingTime: json['closing_time']?.toString().trim() ?? '',
      workingDays: json['working_days']?.toString().trim() ?? '',
      contacts: contactsList,
    );
  }
}
