class AppSettings {
  final bool darkMode;
  final bool dailyReminder;
  final bool nightSummary;
  final bool autoBackup;
  final String reminderTime;
  final String summaryTime;

  const AppSettings({
    this.darkMode = false,
    this.dailyReminder = true,
    this.nightSummary = true,
    this.autoBackup = true,
    this.reminderTime = '08:00',
    this.summaryTime = '21:00',
  });

  AppSettings copyWith({
    bool? darkMode,
    bool? dailyReminder,
    bool? nightSummary,
    bool? autoBackup,
    String? reminderTime,
    String? summaryTime,
  }) =>
      AppSettings(
        darkMode: darkMode ?? this.darkMode,
        dailyReminder: dailyReminder ?? this.dailyReminder,
        nightSummary: nightSummary ?? this.nightSummary,
        autoBackup: autoBackup ?? this.autoBackup,
        reminderTime: reminderTime ?? this.reminderTime,
        summaryTime: summaryTime ?? this.summaryTime,
      );

  Map<String, dynamic> toJson() => {
        'darkMode': darkMode,
        'dailyReminder': dailyReminder,
        'nightSummary': nightSummary,
        'autoBackup': autoBackup,
        'reminderTime': reminderTime,
        'summaryTime': summaryTime,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        darkMode: json['darkMode'] ?? false,
        dailyReminder: json['dailyReminder'] ?? true,
        nightSummary: json['nightSummary'] ?? true,
        autoBackup: json['autoBackup'] ?? true,
        reminderTime: json['reminderTime'] ?? '08:00',
        summaryTime: json['summaryTime'] ?? '21:00',
      );
}
