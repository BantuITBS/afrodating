// lib/models/user.dart
enum MembershipLevel { free, gold, platinum }

class User {
  final String id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String password; // Note: In production, hash this
  final bool termsAccepted;
  final bool privacyAccepted;
  final DateTime registrationDate;
  final MembershipLevel membershipLevel;

  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.password,
    required this.termsAccepted,
    required this.privacyAccepted,
    required this.registrationDate,
    this.membershipLevel = MembershipLevel.free,
  });

  User copyWith({
    String? id,
    String? username,
    String? email,
    String? firstName,
    String? lastName,
    String? password,
    bool? termsAccepted,
    bool? privacyAccepted,
    DateTime? registrationDate,
    MembershipLevel? membershipLevel,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      password: password ?? this.password,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      privacyAccepted: privacyAccepted ?? this.privacyAccepted,
      registrationDate: registrationDate ?? this.registrationDate,
      membershipLevel: membershipLevel ?? this.membershipLevel,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'password': password, // Hash in production
      'terms_accepted': termsAccepted,
      'privacy_accepted': privacyAccepted,
      'registration_date': registrationDate.toIso8601String(),
      'membership_level': membershipLevel.name,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      firstName: map['first_name'] ?? '',
      lastName: map['last_name'] ?? '',
      password: map['password'] ?? '',
      termsAccepted: map['terms_accepted'] ?? false,
      privacyAccepted: map['privacy_accepted'] ?? false,
      registrationDate: DateTime.parse(map['registration_date'] ?? DateTime.now().toIso8601String()),
      membershipLevel: MembershipLevel.values.firstWhere(
        (e) => e.name == map['membership_level'],
        orElse: () => MembershipLevel.free,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          username == other.username &&
          email == other.email;

  @override
  int get hashCode => id.hashCode ^ username.hashCode ^ email.hashCode;

  @override
  String toString() {
    return 'User{id: $id, username: $username, email: $email, firstName: $firstName, lastName: $lastName, membershipLevel: $membershipLevel}';
  }
}