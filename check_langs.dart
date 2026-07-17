// ignore_for_file: avoid_print
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

void main() {
  print('Available Languages:');
  for (var lang in TranslateLanguage.values) {
    print('${lang.name}: ${lang.bcpCode}');
  }
}
