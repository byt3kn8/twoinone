import 'package:flutter/foundation.dart' show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/providers.dart';
import 'app/start_gate.dart';
import 'app/theme.dart';
import 'data/device_id.dart';
import 'data/open_database.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicences();
  final db = await openAppDatabase();
  final deviceId = await loadOrCreateDeviceId();
  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), deviceIdProvider.overrideWithValue(deviceId)],
      child: const TwoinoneApp(),
    ),
  );
}

/// The bundled fonts are SIL Open Font License, which asks us to ship the
/// licence. This lists it on Flutter's built-in licences page.
void _registerFontLicences() {
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Fraunces', 'Inter']) {
      final text = await rootBundle.loadString('assets/fonts/$font-OFL.txt');
      yield LicenseEntryWithLineBreaks([font], text);
    }
  });
}

class TwoinoneApp extends StatelessWidget {
  const TwoinoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // The task switcher title. Uses the strings file like every screen.
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      // Our own strings, plus Flutter's built-in ones (date pickers, back
      // button tooltips). The built-in ones come from material_ui, not the
      // older flutter_localizations classes. English only in v0.1: adding
      // lib/l10n/app_sw.arb later adds Kiswahili to supportedLocales.
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: farmTheme(),
      // Uses the built-in Navigator from MaterialApp. StartGate picks the
      // first screen; later screens push on top with Navigator.push.
      home: const StartGate(),
    );
  }
}
