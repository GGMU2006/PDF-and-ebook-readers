import 'package:material_ui/material_ui.dart';

import 'library_screen.dart';
import 'telemetry.dart';

/// Root widget. [telemetry] can be injected by tests; otherwise the app owns it.
class ReaderApp extends StatefulWidget {
  const ReaderApp({
    super.key,
    this.startupError,
    this.telemetry,
    this.libraryRepositoryFactory,
  });

  final Object? startupError;
  final TelemetryRecorder? telemetry;
  final LibraryRepositoryFactory? libraryRepositoryFactory;

  @override
  State<ReaderApp> createState() => _ReaderAppState();
}

class _ReaderAppState extends State<ReaderApp> {
  late final TelemetryRecorder _telemetry;
  late final bool _ownsTelemetry;

  @override
  void initState() {
    super.initState();
    _ownsTelemetry = widget.telemetry == null;
    _telemetry = widget.telemetry ?? TelemetryRecorder();
    _telemetry.attachFrameTimings();
  }

  @override
  void dispose() {
    _telemetry.detachFrameTimings();
    if (_ownsTelemetry) {
      _telemetry.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PDF Reader',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3F51B5)),
        useMaterial3: true,
      ),
      home: LibraryScreen(
        telemetry: _telemetry,
        startupError: widget.startupError,
        repositoryFactory: widget.libraryRepositoryFactory,
      ),
    );
  }
}
