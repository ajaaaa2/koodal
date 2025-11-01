// lib/presentation/pages/profile/language_settings_page.dart
import 'package:flutter/material.dart';
// Import the reusable widgets from the privacy page
import 'package:flutter_application_1/presentation/pages/profile/widgets/settings_widgets.dart';

class LanguageSettingsPage extends StatefulWidget {
  const LanguageSettingsPage({Key? key}) : super(key: key);

  @override
  State<LanguageSettingsPage> createState() => _LanguageSettingsPageState();
}

class _LanguageSettingsPageState extends State<LanguageSettingsPage> {
  final List<String> _languages = [
    'English (US)',
    'English (UK)',
    'Español',
    'Français',
    'Deutsch',
    'Português',
  ];
  String _selectedLanguage = 'English (US)';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Language',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        children: [
          SectionHeader(title: 'Select Language'), // <-- RENAMED
          SettingCard(
            // <-- RENAMED
            child: ListView.separated(
              itemCount: _languages.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final lang = _languages[index];
                final isSelected = lang == _selectedLanguage;

                return ListTile(
                  title: Text(
                    lang,
                    style: TextStyle(
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.normal,
                      color: isSelected ? const Color(0xFF667eea) : null,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: Color(0xFF667eea))
                      : null,
                  onTap: () {
                    setState(() => _selectedLanguage = lang);
                    // In a real app, you'd save this to preferences
                    // and update the app's locale.
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
