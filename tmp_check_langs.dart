// ignore_for_file: avoid_print
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

void main() {
  print('Available: ${TranslateLanguage.values.map((e) => e.name).join(", ")}');
}
