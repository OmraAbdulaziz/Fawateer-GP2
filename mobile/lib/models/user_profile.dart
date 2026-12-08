/// The logged-in user, as returned by GET /api/me.
class UserProfile {
  final String id;
  final String email;
  final String fullName;
  final String preferredLanguage; // 'ar' or 'en'
  final bool cardLinked;
  final bool consentAccepted;
  final bool notifyNewReceipts;
  final bool notifyDeadlines;

  UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    required this.preferredLanguage,
    required this.cardLinked,
    required this.consentAccepted,
    required this.notifyNewReceipts,
    required this.notifyDeadlines,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      email: json['email'],
      fullName: json['fullName'],
      preferredLanguage: json['preferredLanguage'],
      cardLinked: json['cardLinked'],
      consentAccepted: json['consentAccepted'],
      notifyNewReceipts: json['notifyNewReceipts'],
      notifyDeadlines: json['notifyDeadlines'],
    );
  }

  /// "عمر السلامة" -> "عمر", used in the Home greeting.
  String get firstName => fullName.split(' ').first;
}

/// What login and registration return: the token and the user.
class LoginResult {
  final String token;
  final UserProfile user;

  LoginResult({required this.token, required this.user});
}
