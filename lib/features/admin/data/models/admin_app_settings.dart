class AdminAppSettings {
  const AdminAppSettings({
    required this.guestModeEnabled,
    required this.maintenanceMode,
  });

  const AdminAppSettings.defaults()
      : guestModeEnabled = true,
        maintenanceMode = false;

  final bool guestModeEnabled;
  final bool maintenanceMode;

  factory AdminAppSettings.fromMap(Map<String, dynamic> map) {
    return AdminAppSettings(
      guestModeEnabled: (map['guestModeEnabled'] as bool?) ?? true,
      maintenanceMode: (map['maintenanceMode'] as bool?) ?? false,
    );
  }
}
