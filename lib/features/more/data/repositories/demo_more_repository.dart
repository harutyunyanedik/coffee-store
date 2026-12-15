import '../../../../core/network/result.dart';
import '../../domain/entities/more_overview.dart';
import '../../domain/entities/saved_payment_method.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/more_repository.dart';

/// Demo implementation of [MoreRepository] for the Coffee Store app.
class DemoMoreRepository implements MoreRepository {
  static const _defaultPaymentMethods = [
    SavedPaymentMethod(
      id: 'apple_pay',
      badgeText: 'Pay',
      title: 'Apple Pay',
      subtitle: 'Express default',
      type: SavedPaymentType.applePay,
    ),
    SavedPaymentMethod(
      id: 'visa_4821',
      badgeText: 'VISA',
      title: 'Visa •••• 4821',
      subtitle: 'Expires 09/28',
      type: SavedPaymentType.visa,
      expiry: '09/28',
    ),
    SavedPaymentMethod(
      id: 'mc_9012',
      badgeText: 'MC',
      title: 'Mastercard •••• 9012',
      subtitle: 'Expires 03/27',
      type: SavedPaymentType.mastercard,
      expiry: '03/27',
    ),
    SavedPaymentMethod(
      id: 'cash',
      badgeText: 'CASH',
      title: 'Cash at Counter',
      subtitle: 'Pay on pickup',
      type: SavedPaymentType.cash,
    ),
  ];

  @override
  Future<Result<MoreOverview>> fetchMoreOverview() async {
    return Success<MoreOverview>(
      MoreOverview(
        appVersion: 'v1.0.0',
        profile: UserProfile(
          fullName: 'Ani Sargsyan',
          phoneNumber: '+374 91 22 44 88',
          email: 'ani.sargsyan@mail.am',
          birthday: DateTime(1998, 5, 14),
          memberId: 'CS-4920',
          bonusPoints: 1450,
        ),
        paymentMethods: _defaultPaymentMethods,
        selectedPaymentMethodId: 'apple_pay',
        branchCount: 4,
        notificationsEnabled: true,
        supportEmail: 'support@coffeestore.am',
        supportPhone: '+374 10 55 44 33',
        supportHours: 'Daily · 08:00 – 22:00',
        aboutDescription:
            'Coffee Store roasts single-origin specialty beans in small batches across Yerevan, pairing warm hospitality with skip-the-line mobile pickup.',
      ),
    );
  }

  @override
  Future<Result<UserProfile>> updateProfile(UserProfile profile) async {
    return Success<UserProfile>(profile);
  }

  @override
  Future<Result<void>> deleteAccount() async {
    return const Success<void>(null);
  }
}
