class ParentProfileRequest {
  final String userId;
  final String userEmail;
  final String name;
  final String? phone;
  final String? emergencyContact;
  final String preferredLanguage;
  final String temperatureUnit;
  final bool summaryEmails;
  final bool pushNotifications;
  final bool emailNotifications;
  final String quietHours;
  final String? aboutMe;

  const ParentProfileRequest({
    required this.userId,
    required this.userEmail,
    required this.name,
    this.phone,
    this.emergencyContact,
    required this.preferredLanguage,
    required this.temperatureUnit,
    required this.summaryEmails,
    required this.pushNotifications,
    required this.emailNotifications,
    required this.quietHours,
    this.aboutMe,
  });

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'user_email': userEmail,
        'name': name,
        'phone': phone,
        'emergency_contact': emergencyContact,
        'preferred_language': preferredLanguage,
        'temperature_unit': temperatureUnit,
        'summary_emails': summaryEmails,
        'push_notifications': pushNotifications,
        'email_notifications': emailNotifications,
        'quiet_hours': quietHours,
        'about_me': aboutMe,
      };
}
