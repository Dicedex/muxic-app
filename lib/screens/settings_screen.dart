import 'package:flutter/material.dart';
import 'profile_screen.dart';

/// Unified Profile & Settings entry point kept for `/settings` route compatibility.
class DundaSettingsScreen extends StatelessWidget {
  const DundaSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DundaProfileScreen();
  }
}
