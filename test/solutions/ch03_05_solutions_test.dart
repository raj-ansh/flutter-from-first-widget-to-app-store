import 'dart:async';
import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:fcr_code/ch03/order_summary.dart';
import 'package:fcr_code/ch05/retry.dart';
import 'package:fcr_code/solutions/ch03_solutions.dart';
import 'package:fcr_code/solutions/ch04_solutions.dart';
import 'package:fcr_code/solutions/ch05_solutions.dart';
import 'package:flutter_test/flutter_test.dart';

/// A Random that always returns the same "random" double.
class FixedRandom implements Random {
  FixedRandom(this.value);
  final double value;

  @override
  double nextDouble() => value;
  @override
  int nextInt(int max) => 0;
  @override
  bool nextBool() => false;
}

void main() {
  group('Chapter 3', () {
    test('initials', () {
      expect(initials('asha verma'), 'AV');
      expect(initials('  ada   king  lovelace '), 'AKL');
      expect(initials('   '), '');
    });

    test('averageOrNull', () {
      expect(averageOrNull([]), isNull);
      expect(averageOrNull([1, 2, 4]), closeTo(2.333, 0.001));
      expect(describeAverage([]), 'Average: no data');
      expect(describeAverage([3, 4]), 'Average: 3.5');
    });

    // #docregion coupon-test
    const cart = [CartLine(sku: 'A', name: 'Mug', unitPrice: 12)];

    test('a fixed coupon is subtracted before shipping and tax', () {
      final s = summarizeWithCoupon(cart, couponAmount: 5, taxRate: 0);
      expect(s.discount, 5);
      expect(s.total, 12 - 5 + 5); // subtotal - coupon + shipping
    });

    test('a coupon larger than the subtotal never makes it negative', () {
      final s = summarizeWithCoupon(cart, couponAmount: 50, taxRate: 0);
      expect(s.discount, 12);
      expect(s.total, 5); // only shipping is left
    });

    test('percentage and amount together are refused', () {
      expect(
        () => summarizeWithCoupon(cart, couponPercent: 10, couponAmount: 5),
        throwsArgumentError,
      );
    });
    // #enddocregion coupon-test

    test('percentage coupons still follow the Chapter 3 rules', () {
      expect(summarizeWithCoupon(cart, couponPercent: 10).discount, 1.2);
      expect(
        () => summarizeWithCoupon(cart, couponPercent: 80),
        throwsRangeError,
      );
    });
  });

  group('Chapter 4', () {
    test('Contact.fromCsv', () {
      final c = Contact.fromCsv('Asha,asha@example.com,555-0101');
      expect(c.name, 'Asha');
      expect(c.phone, '555-0101');
      expect(Contact.fromCsv('Ben, ben@example.com').phone, isNull);
      expect(() => Contact.fromCsv('just a name'), throwsFormatException);
    });

    // #docregion set-test
    test('two contacts with the same data are one in a set', () {
      final contacts = {
        Contact.fromCsv('Asha,asha@example.com,555-0101'),
        const Contact(
          name: 'Asha',
          email: 'asha@example.com',
          phone: '555-0101',
        ),
      };
      expect(contacts, hasLength(1));
      expect(
        contacts.single.toString(),
        'Contact(Asha, asha@example.com, 555-0101)',
      );
    });
    // #enddocregion set-test

    test('render covers every LoadState', () {
      expect(render(const Loading()), 'Loading...');
      expect(render(const Loaded([])), 'Nothing here yet.');
      expect(render(const Loaded(['a', 'b'])), 'a, b');
      expect(render(const LoadError('offline')), 'Error: offline');
    });
  });

  group('Chapter 5', () {
    test('greetLater with await and then', () {
      fakeAsync((time) {
        final said = <String>[];
        unawaited(greetBothWays(said.add));
        time.elapse(const Duration(seconds: 1));
        expect(said, ['Hello, Asha!', 'Both started']);
        time.elapse(const Duration(seconds: 1));
        expect(said, ['Hello, Asha!', 'Both started', 'Hello, Ben!']);
      });
    });

    test('ticker emits the remaining seconds', () {
      fakeAsync((time) {
        final values = <int>[];
        ticker(10).take(3).listen(values.add);
        time.elapse(const Duration(seconds: 5));
        expect(values, [10, 9, 8]);
      });
    });

    // #docregion jitter-test
    test('jitter scales each delay by 0.8 to 1.2', () {
      for (final (random, expected) in [(0.0, 0.8), (0.5, 1.0), (1.0, 1.2)]) {
        fakeAsync((time) {
          final delays = <Duration>[];
          var calls = 0;
          unawaited(
            retryWithJitter<String>(
              () async {
                if (++calls < 3) throw const RetryableException('busy');
                return 'ok';
              },
              initialDelay: const Duration(milliseconds: 100),
              random: FixedRandom(random),
              onDelay: delays.add,
            ),
          );
          time.elapse(const Duration(seconds: 5));
          expect(delays, [
            const Duration(milliseconds: 100) * expected,
            const Duration(milliseconds: 200) * expected,
          ]);
        });
      }
    });
    // #enddocregion jitter-test
  });
}
