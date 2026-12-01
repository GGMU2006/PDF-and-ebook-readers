import 'package:material_ui/material_ui.dart';
import 'package:reader_pdf/reader_pdf.dart';

import 'src/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Object? startupError;
  try {
    await initializePdfEngine();
  } catch (error) {
    startupError = error;
  }
  runApp(ReaderApp(startupError: startupError));
}
