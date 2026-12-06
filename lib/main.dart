import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'data/spot_store.dart';
import 'screens/shell.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(_lightStatusBar);
  runApp(const StudySpotApp());
}

const _lightStatusBar = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
);

class StudySpotApp extends StatefulWidget {
  const StudySpotApp({super.key});

  @override
  State<StudySpotApp> createState() => _StudySpotAppState();
}

class _StudySpotAppState extends State<StudySpotApp> {
  final SpotStore _store = SpotStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      store: _store,
      child: MaterialApp(
        title: 'StudyNest',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        builder: (context, child) {
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: _lightStatusBar,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const AppShell(),
      ),
    );
  }
}
