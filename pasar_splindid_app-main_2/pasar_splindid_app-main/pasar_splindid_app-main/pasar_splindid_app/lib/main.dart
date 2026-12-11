import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pasar_splindid_app/app/app_dependencies.dart';
import 'package:pasar_splindid_app/app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: const [SystemUiOverlay.bottom],
  );
  runApp(PasarSplendidApp(dependencies: AppDependencies()));
}
