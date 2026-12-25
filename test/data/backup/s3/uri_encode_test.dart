import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/s3/uri_encode.dart';

void main() {
  test('what an address takes stays as it is', () {
    const kept =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';

    expect(uriEncode(kept), kept);
  });

  test('every other sign becomes its code, in capital letters', () {
    expect(uriEncode(' !"#\$%&\'()'), '%20%21%22%23%24%25%26%27%28%29');
    expect(uriEncode('*+,/:;<=>?@'), '%2A%2B%2C%2F%3A%3B%3C%3D%3E%3F%40');
    expect(uriEncode(r'[\]^`{|}'), '%5B%5C%5D%5E%60%7B%7C%7D');
  });

  test('a sign of control has two digits', () {
    expect(uriEncode('\n'), '%0A');
  });

  test('a letter outside ASCII becomes its bytes in UTF-8', () {
    expect(uriEncode('ã'), '%C3%A3');
    expect(uriEncode('😀'), '%F0%9F%98%80');
  });
}
