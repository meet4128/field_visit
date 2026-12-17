import 'package:field_visits/app/app.dart';
import 'package:field_visits/app/injection.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  runApp(const FieldVisitsApp());
}
