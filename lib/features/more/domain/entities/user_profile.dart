import 'package:equatable/equatable.dart';

/// Authenticated customer's profile details shown in `05A` and `05C`.
class UserProfile extends Equatable {
  const UserProfile({
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.birthday,
    required this.memberId,
    required this.bonusPoints,
    this.isPhoneVerified = true,
  });

  final String fullName;
  final String phoneNumber;
  final bool isPhoneVerified;
  final String email;
  final DateTime birthday;
  final String memberId;
  final int bonusPoints;

  UserProfile copyWith({
    String? fullName,
    String? phoneNumber,
    bool? isPhoneVerified,
    String? email,
    DateTime? birthday,
    String? memberId,
    int? bonusPoints,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      email: email ?? this.email,
      birthday: birthday ?? this.birthday,
      memberId: memberId ?? this.memberId,
      bonusPoints: bonusPoints ?? this.bonusPoints,
    );
  }

  @override
  List<Object?> get props => [
        fullName,
        phoneNumber,
        isPhoneVerified,
        email,
        birthday,
        memberId,
        bonusPoints,
      ];
}
