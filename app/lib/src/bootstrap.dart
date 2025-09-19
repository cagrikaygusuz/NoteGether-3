import 'package:flutter/material.dart';

import 'package:app/src/core/di/injection_container.dart';
import 'app/app.dart';

Future<void> bootstrap() async {
  await configureDependencies();
  runApp(const NoteGetherApp());
}
