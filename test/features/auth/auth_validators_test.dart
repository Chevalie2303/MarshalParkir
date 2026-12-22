import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/features/auth/presentation/auth_form_data.dart';

void main() {
  group('AuthValidators.validateIdentifier', () {
    test('menerima email atau nomor HP Indonesia yang valid', () {
      expect(AuthValidators.validateIdentifier('user@contoh.com'), isNull);
      expect(AuthValidators.validateIdentifier('081234567890'), isNull);
      expect(AuthValidators.validateIdentifier('+62812-3456-7890'), isNull);
      expect(AuthValidators.validateIdentifier('628571234567'), isNull);
    });

    test('menolak kosong atau format tidak valid', () {
      expect(
        AuthValidators.validateIdentifier(''),
        AppStrings.authErrIdentifierRequired,
      );
      expect(
        AuthValidators.validateIdentifier('bukan-email'),
        AppStrings.authErrIdentifierInvalid,
      );
      expect(
        AuthValidators.validateIdentifier('02112345'),
        AppStrings.authErrIdentifierInvalid,
      );
    });
  });

  group('AuthValidators lainnya', () {
    test('validateEmail dan validateOptionalPhone', () {
      expect(AuthValidators.validateEmail('nama@contoh.com'), isNull);
      expect(AuthValidators.validateEmail(''), AppStrings.authErrEmailRequired);
      expect(
        AuthValidators.validateEmail('salah@'),
        AppStrings.authErrEmailInvalid,
      );

      expect(AuthValidators.validateOptionalPhone(''), isNull);
      expect(AuthValidators.validateOptionalPhone('   '), isNull);
      expect(AuthValidators.validateOptionalPhone('081234567890'), isNull);
      expect(
        AuthValidators.validateOptionalPhone('12345'),
        AppStrings.authErrPhoneInvalid,
      );
    });

    test('validateFullName, password, dan konfirmasi', () {
      expect(AuthValidators.validateFullName(''), AppStrings.authErrNameRequired);
      expect(
        AuthValidators.validateFullName('Ab'),
        AppStrings.authErrNameTooShort,
      );
      expect(AuthValidators.validateFullName('Budi Santoso'), isNull);

      expect(
        AuthValidators.validateLoginPassword('12345'),
        AppStrings.authErrPasswordMinLogin,
      );
      expect(AuthValidators.validateLoginPassword('123456'), isNull);

      expect(
        AuthValidators.validateRegisterPassword('1234567'),
        AppStrings.authErrPasswordMinRegister,
      );
      expect(AuthValidators.validateRegisterPassword('12345678'), isNull);

      expect(
        AuthValidators.validateConfirmPassword('', '12345678'),
        AppStrings.authErrConfirmRequired,
      );
      expect(
        AuthValidators.validateConfirmPassword('87654321', '12345678'),
        AppStrings.authErrConfirmMismatch,
      );
      expect(
        AuthValidators.validateConfirmPassword('12345678', '12345678'),
        isNull,
      );
    });
  });
}
