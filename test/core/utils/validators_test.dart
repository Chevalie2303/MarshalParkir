import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/core/utils/validators.dart';

void main() {
  group('PlateUtils.normalize', () {
    test('mengubah ke huruf besar dan merapikan spasi', () {
      expect(PlateUtils.normalize('  b 1234   xyz '), 'B 1234 XYZ');
    });

    test('compact menghapus spasi', () {
      expect(PlateUtils.compact('b 1234 xyz'), 'B1234XYZ');
    });
  });

  group('PlateUtils.isValid', () {
    test('menerima plat umum', () {
      expect(PlateUtils.isValid('B 1234 XYZ'), isTrue);
      expect(PlateUtils.isValid('AB 1 A'), isTrue);
    });

    test('menolak plat kosong / format salah', () {
      expect(PlateUtils.isValid(''), isFalse);
      expect(PlateUtils.isValid('1234'), isFalse);
      expect(PlateUtils.isValid('B 12345 XYZ'), isFalse);
    });
  });

  group('ChassisUtils', () {
    test('normalisasi membuang spasi dan tanda hubung', () {
      expect(ChassisUtils.normalize(' mh1 ab-123 '), 'MH1AB123');
    });

    test('validasi panjang & karakter', () {
      expect(ChassisUtils.isValid('MH1AB1234567890'), isTrue);
      expect(ChassisUtils.isValid('ABC'), isFalse);
      // VIN tidak memakai I, O, Q
      expect(ChassisUtils.isValid('MH1AB1O3'), isFalse);
    });
  });
}
