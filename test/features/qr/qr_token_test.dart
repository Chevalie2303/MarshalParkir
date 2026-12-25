import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/features/qr/domain/qr_token.dart';

void main() {
  group('QrTokenGenerator', () {
    test('menghasilkan token hex acak 64 karakter', () {
      final generator = QrTokenGenerator();
      final tokenA = generator.generate();
      final tokenB = generator.generate();

      expect(tokenA.length, 64);
      expect(tokenB.length, 64);
      expect(tokenA, isNot(tokenB));
      expect(QrTokenGenerator.isValidFormat(tokenA), isTrue);
    });

    test('menolak format token pendek, berjarak, atau bukan hex', () {
      expect(QrTokenGenerator.isValidFormat(''), isFalse);
      expect(QrTokenGenerator.isValidFormat('abcd1234'), isFalse);
      expect(QrTokenGenerator.isValidFormat(' ${'a' * 64}'), isFalse);
      expect(
        QrTokenGenerator.isValidFormat('B1234XYZ|Zakia|MH12345678901234'),
        isFalse,
      );
    });

    test('mendeteksi kebocoran data pribadi di dalam token', () {
      expect(
        QrTokenGenerator.doesNotContainPersonalData(
          '${'a' * 32}b1234xyz',
          plateNumber: 'B 1234 XYZ',
          stnkName: 'Zakia',
        ),
        isFalse,
      );
      expect(
        QrTokenGenerator.doesNotContainPersonalData(
          '${'a' * 32}zakia',
          plateNumber: 'B 1234 XYZ',
          stnkName: 'Zakia',
        ),
        isFalse,
      );
      expect(
        QrTokenGenerator.doesNotContainPersonalData(
          '${'f' * 32}mh1abc12345',
          plateNumber: 'B 1234 XYZ',
          stnkName: 'Zakia',
          chassisNumber: 'MH1ABC12345',
        ),
        isFalse,
      );
      expect(
        QrTokenGenerator.doesNotContainPersonalData(
          QrTokenGenerator().generate(),
          plateNumber: 'B 1234 XYZ',
          stnkName: 'Zakia',
          chassisNumber: 'MH1ABC12345',
        ),
        isTrue,
      );
    });
  });
}
