import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/user_role.dart';

/// Data input dari form login yang siap diteruskan ke repository autentikasi.
@immutable
class LoginFormData {
  const LoginFormData({
    required this.identifier,
    required this.password,
    this.role = UserRole.user,
  });

  final String identifier;
  final String password;
  final UserRole role;
}

/// Data input dari form pendaftaran akun baru.
@immutable
class RegisterFormData {
  const RegisterFormData({
    required this.fullName,
    required this.email,
    required this.password,
    this.phone,
  });

  final String fullName;
  final String email;
  final String? phone;
  final String password;
}

/// Kumpulan validator sisi UI untuk form autentikasi.
class AuthValidators {
  const AuthValidators._();

  static final RegExp _emailPattern =
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _phonePattern =
      RegExp(r'^(?:\+62|62|0)8[1-9][0-9]{6,11}$');

  static String _cleanPhone(String raw) {
    return raw.trim().replaceAll(RegExp(r'[\s-]'), '');
  }

  static bool isValidEmail(String raw) => _emailPattern.hasMatch(raw.trim());

  static bool isValidPhone(String raw) =>
      _phonePattern.hasMatch(_cleanPhone(raw));

  static String? validateIdentifier(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return AppStrings.authErrIdentifierRequired;
    if (isValidEmail(value) || isValidPhone(value)) return null;
    return AppStrings.authErrIdentifierInvalid;
  }

  static String? validateEmail(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return AppStrings.authErrEmailRequired;
    if (!isValidEmail(value)) return AppStrings.authErrEmailInvalid;
    return null;
  }

  static String? validateOptionalPhone(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return null;
    if (!isValidPhone(value)) return AppStrings.authErrPhoneInvalid;
    return null;
  }

  static String? validateFullName(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return AppStrings.authErrNameRequired;
    if (value.length < 3) return AppStrings.authErrNameTooShort;
    return null;
  }

  static String? validateLoginPassword(String? raw) {
    final value = raw ?? '';
    if (value.isEmpty) return AppStrings.authErrPasswordRequired;
    if (value.length < 6) return AppStrings.authErrPasswordMinLogin;
    return null;
  }

  static String? validateRegisterPassword(String? raw) {
    final value = raw ?? '';
    if (value.isEmpty) return AppStrings.authErrPasswordRequired;
    if (value.length < 8) return AppStrings.authErrPasswordMinRegister;
    return null;
  }

  static String? validateConfirmPassword(String? raw, String password) {
    final value = raw ?? '';
    if (value.isEmpty) return AppStrings.authErrConfirmRequired;
    if (value != password) return AppStrings.authErrConfirmMismatch;
    return null;
  }
}
