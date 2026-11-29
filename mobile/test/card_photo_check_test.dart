import 'package:flutter_test/flutter_test.dart';
import 'package:securecampus/core/utils/card_photo_check.dart';

void main() {
  test('accepts a card that shows the registration number, however it is spaced', () {
    expect(textShowsRegistration('COMSATS University\nAyesha Khan\nCIIT/FA23-BSE-001/ATK', 'fa23-bse-001'), isTrue);
    expect(textShowsRegistration('FA23 BSE 001', 'FA23-BSE-001'), isTrue);
  });

  test('forgives characters the camera commonly confuses', () {
    expect(textShowsRegistration('FA23-8SE-OOI', 'FA23-BSE-001'), isTrue);
  });

  test('rejects other pictures and other cards', () {
    expect(textShowsRegistration('', 'FA23-BSE-001'), isFalse);
    expect(textShowsRegistration('Library timings 9 to 5', 'FA23-BSE-001'), isFalse);
    expect(textShowsRegistration('FA23-BSE-002', 'FA23-BSE-001'), isFalse);
  });
}
