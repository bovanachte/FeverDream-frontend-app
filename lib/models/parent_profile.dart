class ParentProfile {
  final int id;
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

  const ParentProfile({
    required this.id,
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

  factory ParentProfile.fromJson(Map<String, dynamic> json) => ParentProfile(
        id: json['id'] as int,
        userId: json['user_id'] as String? ?? '',
        userEmail: json['user_email'] as String? ?? '',
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String?,
        emergencyContact: json['emergency_contact'] as String?,
        preferredLanguage:
            json['preferred_language'] as String? ?? 'English',
        temperatureUnit: json['temperature_unit'] as String? ?? '°C',
        summaryEmails: json['summary_emails'] as bool? ?? true,
        pushNotifications: json['push_notifications'] as bool? ?? true,
        emailNotifications: json['email_notifications'] as bool? ?? true,
        quietHours: json['quiet_hours'] as String? ?? '22:00 - 07:00',
        aboutMe: json['about_me'] as String?,
      );
}
