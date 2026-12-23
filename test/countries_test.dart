import 'package:flutter_test/flutter_test.dart';
import 'package:intl_phone_field/countries.dart';

void main() {
  Country byCode(String code) => countries.singleWhere((c) => c.code == code);

  test('every country has a unique code and a sane length range', () {
    expect(countries.map((c) => c.code).toSet().length, countries.length);
    for (final c in countries) {
      expect(c.minLength, greaterThan(0), reason: c.code);
      expect(c.minLength, lessThanOrEqualTo(c.maxLength), reason: c.code);
      // E.164: country code + national number is at most 15 digits. Germany is
      // the known exception in libphonenumber.
      if (c.code != 'DE') {
        expect(c.fullCountryCode.length + c.maxLength, lessThanOrEqualTo(15), reason: c.code);
      }
    }
  });

  test('allowLandline only widens the default limits', () {
    for (final c in countries) {
      expect(c.minLengthFor(), c.minLength, reason: c.code);
      expect(c.maxLengthFor(), c.maxLength, reason: c.code);
      expect(c.minLengthFor(allowLandline: true), lessThanOrEqualTo(c.minLength), reason: c.code);
      expect(c.maxLengthFor(allowLandline: true), greaterThanOrEqualTo(c.maxLength), reason: c.code);
    }
  });

  test('default limits: kept, widened and corrected countries', () {
    const expected = {
      // unchanged
      'TR': [10, 10], 'FR': [9, 9], 'US': [10, 10],
      // unchanged, landlines differ
      'GB': [10, 10], 'DE': [9, 13], 'PL': [9, 9], 'BE': [9, 9],
      // missing mobile lengths added
      'BR': [10, 11], 'ID': [9, 13],
      // were wrong
      'TD': [8, 8], 'HR': [8, 9], 'KE': [9, 9],
    };
    expected.forEach((code, range) {
      final c = byCode(code);
      expect([c.minLength, c.maxLength], range, reason: code);
    });
    final de = byCode('DE');
    expect([de.minLengthFor(allowLandline: true), de.maxLengthFor(allowLandline: true)], [5, 15]);
    expect(byCode('BE').minLengthFor(allowLandline: true), 8);
  });

  test('real mobile numbers fit the length range of their country', () {
    const numbers = {
      'TR': '5321234567',
      'IT': '3123456789',
      'FI': '412345678',
      'HR': '921234567',
      'RS': '601234567',
      'ME': '67622901',
      'KE': '712123456',
      'KR': '1020000000',
      'VN': '912345678',
      'TD': '63012345',
      'CG': '061234567',
      'BJ': '0195123456',
      'SV': '70123456',
      'UY': '94231234',
      'BY': '294911911',
      'FR': '612345678',
      'GG': '7781123456',
    };
    numbers.forEach((code, number) {
      final c = byCode(code);
      expect(number.length, inInclusiveRange(c.minLength, c.maxLength), reason: code);
    });
  });
}
