import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/app_failure.dart';
import '../../../../core/network/result.dart';
import '../../../menu/domain/entities/checkout_options.dart';
import '../../domain/entities/saved_payment_method.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/more_repository.dart';
import 'more_state.dart';

/// Shared cubit coordinating `05A`/`05B` More, `05C` Profile Details,
/// `05D` Payment Methods, and notification/payment preferences.
class MoreCubit extends Cubit<MoreState> {
  MoreCubit(
    this._repository, {
    void Function(PaymentMethodOption)? onPaymentMethodSynced,
  })  : _onPaymentMethodSynced = onPaymentMethodSynced,
        super(const MoreState());

  final MoreRepository _repository;
  final void Function(PaymentMethodOption)? _onPaymentMethodSynced;

  Future<void> load() async {
    emit(
      state.copyWith(
        status: MoreLoadStatus.loading,
        clearFailure: true,
      ),
    );
    await _fetchOverview();
  }

  Future<void> refresh() => _fetchOverview();

  Future<void> _fetchOverview() async {
    final result = await _repository.fetchMoreOverview();
    if (isClosed) return;

    result.when(
      success: (overview) {
        emit(
          state.copyWith(
            status: MoreLoadStatus.loaded,
            overview: overview,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            status: state.overview == null
                ? MoreLoadStatus.failure
                : MoreLoadStatus.loaded,
            failure: failure,
          ),
        );
      },
    );
  }

  void toggleNotifications(bool enabled) {
    final overview = state.overview;
    if (overview == null) return;
    emit(
      state.copyWith(
        overview: overview.copyWith(notificationsEnabled: enabled),
      ),
    );
  }

  void selectPaymentMethod(String methodId) {
    final overview = state.overview;
    if (overview == null) return;

    SavedPaymentMethod? matched;
    for (final method in overview.paymentMethods) {
      if (method.id == methodId) {
        matched = method;
        break;
      }
    }
    if (matched == null) return;

    emit(
      state.copyWith(
        overview: overview.copyWith(selectedPaymentMethodId: methodId),
      ),
    );
    _syncCheckoutPaymentMethod(matched.type);
  }

  void addCard({
    required String cardNumberDigits,
    required String expiry,
  }) {
    final overview = state.overview;
    if (overview == null) return;

    final digits = cardNumberDigits.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return;

    final last4 = digits.substring(digits.length - 4);
    final isVisa = digits.startsWith('4');
    final type = isVisa ? SavedPaymentType.visa : SavedPaymentType.mastercard;
    final id =
        '${isVisa ? 'visa' : 'mc'}_${last4}_${overview.paymentMethods.length + 1}';

    final trimmedExpiry = expiry.trim();
    final newCard = SavedPaymentMethod(
      id: id,
      badgeText: isVisa ? 'VISA' : 'MC',
      title: '${isVisa ? 'Visa' : 'Mastercard'} •••• $last4',
      subtitle: 'Expires $trimmedExpiry',
      type: type,
      expiry: trimmedExpiry,
    );

    final updatedList = List<SavedPaymentMethod>.from(overview.paymentMethods)
      ..add(newCard);

    emit(
      state.copyWith(
        overview: overview.copyWith(
          paymentMethods: updatedList,
          selectedPaymentMethodId: id,
        ),
      ),
    );
    _syncCheckoutPaymentMethod(type);
  }

  Future<Result<UserProfile>> saveProfile({
    required String fullName,
    required String email,
    required DateTime birthday,
  }) async {
    final overview = state.overview;
    if (overview == null) {
      return const Failure<UserProfile>(
        ValidationFailure(message: 'Profile is not loaded yet.'),
      );
    }

    emit(state.copyWith(isSavingProfile: true, clearFailure: true));
    final updatedProfile = overview.profile.copyWith(
      fullName: fullName.trim(),
      email: email.trim(),
      birthday: birthday,
    );

    final result = await _repository.updateProfile(updatedProfile);
    if (isClosed) return result;

    result.when(
      success: (saved) {
        emit(
          state.copyWith(
            isSavingProfile: false,
            overview: overview.copyWith(profile: saved),
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            isSavingProfile: false,
            failure: failure,
          ),
        );
      },
    );

    return result;
  }

  Future<Result<void>> deleteAccount() async {
    emit(state.copyWith(isDeletingAccount: true, clearFailure: true));
    final result = await _repository.deleteAccount();
    if (isClosed) return result;

    result.when(
      success: (_) {
        emit(
          state.copyWith(
            isDeletingAccount: false,
            clearFailure: true,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            isDeletingAccount: false,
            failure: failure,
          ),
        );
      },
    );

    return result;
  }

  void _syncCheckoutPaymentMethod(SavedPaymentType type) {
    final callback = _onPaymentMethodSynced;
    if (callback == null) return;
    final mapped = switch (type) {
      SavedPaymentType.applePay => PaymentMethodOption.applePay,
      SavedPaymentType.visa ||
      SavedPaymentType.mastercard =>
        PaymentMethodOption.savedCard,
      SavedPaymentType.cash => PaymentMethodOption.atCounter,
    };
    callback(mapped);
  }
}
