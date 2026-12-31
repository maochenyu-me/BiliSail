// 二改开始：扫码登录-跳转登录单元测试
import 'package:bilisail/features/auth/domain/official_app_login.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('officialAppLoginUri', () {
    test('encodes query, fragment and Chinese characters', () {
      const url =
          'https://account.bilibili.com/h5/account-h5/auth/scan-web'
          '?navhide=1&callback=close&qrcode_key=abc&name=中文#section';
      expect(
        officialAppLoginUri(url),
        'bilibili://browser?url='
        'https%3A%2F%2Faccount.bilibili.com%2Fh5%2Faccount-h5%2Fauth%2Fscan-web'
        '%3Fnavhide%3D1%26callback%3Dclose%26qrcode_key%3Dabc'
        '%26name%3D%E4%B8%AD%E6%96%87%23section',
      );
    });

    test('encodes existing percent escapes and plus only once', () {
      const url = 'https://example.test/qr?next=a%2Fb&x=1+2';
      final result = officialAppLoginUri(url);
      expect(
        result,
        'bilibili://browser?url='
        'https%3A%2F%2Fexample.test%2Fqr%3Fnext%3Da%252Fb%26x%3D1%2B2',
      );
      expect(result, contains('a%252Fb'));
      expect(result, isNot(contains('a%25252Fb')));
      expect(result, contains('1%2B2'));
    });

    test('encodes spaces as %20', () {
      expect(
        officialAppLoginUri('https://example.test/a b?q=c d'),
        'bilibili://browser?url='
        'https%3A%2F%2Fexample.test%2Fa%20b%3Fq%3Dc%20d',
      );
    });

    test('accepts http URLs', () {
      expect(
        officialAppLoginUri('http://example.test/login'),
        'bilibili://browser?url=http%3A%2F%2Fexample.test%2Flogin',
      );
    });

    test('rejects non-http schemes and empty hosts', () {
      expect(officialAppLoginUri('bilibili://browser?url=x'), isNull);
      expect(officialAppLoginUri('javascript:alert(1)'), isNull);
      expect(officialAppLoginUri('https://'), isNull);
      expect(officialAppLoginUri('https:///path'), isNull);
      expect(officialAppLoginUri('http://?x=1'), isNull);
      expect(officialAppLoginUri('not a url'), isNull);
    });
  });
}
// 二改结束
