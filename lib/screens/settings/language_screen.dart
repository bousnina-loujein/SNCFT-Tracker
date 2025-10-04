import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../i18n/language_controller.dart'; // <-- to call setLocale

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String _selectedLanguage = 'English';

  final List<String> _languages = const [
    'English',
    'Arabic',
    'French',
    'Italian',
    'German',
    'Spanish',
  ];

  @override
  void initState() {
    super.initState();
    // Initialize dropdown from currently saved locale so UI reflects app state.
    final code = LanguageController.instance.locale.languageCode;
    _selectedLanguage = switch (code) {
      'ar' => 'Arabic',
      'fr' => 'French',
      'it' => 'Italian',
      'de' => 'German',
      'es' => 'Spanish',
      _ => 'English',
    };
  }

  /// helper to map the display name to Locale code
  Locale _localeFromName(String name) {
    switch (name) {
      case 'Arabic':
        return const Locale('ar');
      case 'French':
        return const Locale('fr');
      case 'Italian':
        return const Locale('it');
      case 'German':
        return const Locale('de');
      case 'Spanish':
        return const Locale('es');
      case 'English':
      default:
        return const Locale('en');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Artistic Top Blob
          Positioned(
            top: -120,
            left: -120,
            child: Container(
              width: 280,
              height: 280,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, Color(0xFF00579C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomRight: Radius.circular(300),
                ),
              ),
            ),
          ),
          // Artistic Bottom Blob
          Positioned(
            bottom: -100,
            right: -100,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.25),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(300),
                ),
              ),
            ),
          ),

          // Back button (return)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 8, top: 8),
              child: Material(
                color: Colors.white.withOpacity(0.7),
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Back',
                  icon: const Icon(Icons.arrow_back, color: Colors.black87),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 30),
                  const Center(
                    child: Text(
                      "Language Settings",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),

                  // Dropdown card
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.language, color: AppColors.primary),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedLanguage,
                              isExpanded: true,
                              items: _languages.map((String lang) {
                                return DropdownMenuItem<String>(
                                  value: lang,
                                  child: Text(lang),
                                );
                              }).toList(),
                              onChanged: (String? value) {
                                if (value == null) return;
                                setState(() => _selectedLanguage = value);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Save button
                  ElevatedButton(
                    onPressed: () async {
                      final locale = _localeFromName(_selectedLanguage);
                      // Tell the app to switch locale (LanguageController notifies MyApp)
                      await LanguageController.instance.setLocale(locale);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Language set to $_selectedLanguage (${locale.languageCode})',
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      "Save Language",
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
