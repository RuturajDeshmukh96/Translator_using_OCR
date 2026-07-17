// ignore_for_file: avoid_print
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Diag TranslateLanguage', () {
    print('LANGS START');
    for (var lang in TranslateLanguage.values) {
      print('LANG: ${lang.name} -> ${lang.bcpCode}');
    }
    print('LANGS END');
  });
}
