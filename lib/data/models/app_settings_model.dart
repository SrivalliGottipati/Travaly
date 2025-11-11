class AppSettings {
  final String googleMapApi;
  final bool maintenanceMode;
  final String playStoreLink;
  final String privacyUrl;
  final String termsUrl;
  final String contactEmail;
  final String contactNumber;

  AppSettings({
    required this.googleMapApi,
    required this.maintenanceMode,
    required this.playStoreLink,
    required this.privacyUrl,
    required this.termsUrl,
    required this.contactEmail,
    required this.contactNumber,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    return AppSettings(
      googleMapApi: data['googleMapApi'] ?? '',
      maintenanceMode: data['appMaintenanceMode'] ?? false,
      playStoreLink: data['playStoreLink'] ?? '',
      privacyUrl: data['privacyUrl'] ?? '',
      termsUrl: data['termsAndConditionUrl'] ?? '',
      contactEmail: data['contactEmailId'] ?? '',
      contactNumber: data['conatctNumber'] ?? '',
    );
  }
}
