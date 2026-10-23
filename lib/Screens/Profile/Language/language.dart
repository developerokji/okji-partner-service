import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:okji_partner_service/Constant/appLocale.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Language extends StatefulWidget {
  const Language({super.key});

  @override
  State<Language> createState() => _LanguageState();
}

class _LanguageState extends State<Language> {
  int _selectedIndex = 0;

  // ─── Language options ──────────────────────────────────────────────────
  final List<Map<String, String>> _languages = [
    {"title": "English", "subtitle": "English", "flag": "🇬🇧", "code": "en"},
    {"title": "हिंदी", "subtitle": "Hindi", "flag": "🇮🇳", "code": "hi"},
    {"title": "मराठी", "subtitle": "Marathi", "flag": "🇮🇳", "code": "mr"},
  ];

  @override
  void initState() {
    super.initState();
    // ─── Pre-select the currently active language ──────────────────────
    final currentCode =
        FlutterLocalization.instance.currentLocale?.languageCode ?? 'en';
    final idx = _languages.indexWhere((l) => l['code'] == currentCode);
    if (idx != -1) {
      _selectedIndex = idx;
    }
  }

  // ─── Apply & persist chosen language ────────────────────────────────────
  Future<void> _applyLanguage() async {
    final selectedCode = _languages[_selectedIndex]['code']!;

    // 1. Switch app language instantly (triggers MyApp rebuild via callback)
    FlutterLocalization.instance.translate(selectedCode);

    // 2. Persist so it survives app restart
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', selectedCode);

    // 3. Go back
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryRed = Color(0xFFD94B58);
    const Gradient primaryGradient = LinearGradient(
      colors: [Color(0xFFF180D8), primaryRed],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ─── Scrollable content ───────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    // Globe icon
                    Container(
                      width: 75,
                      height: 75,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: primaryGradient,
                      ),
                      child: const Icon(
                        Icons.language,
                        color: Colors.white,
                        size: 45,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Title
                    Text(
                      context.formatString(AppLocale.selectLanguage, []),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Subtitle
                    Text(
                      context.formatString(AppLocale.chooseLanguage, []),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 35),

                    // ─── Language option cards ──────────────────────────
                    ...List.generate(_languages.length, (index) {
                      final isSelected = _selectedIndex == index;
                      final lang = _languages[index];

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedIndex = index;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primaryRed.withOpacity(0.04)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? primaryRed
                                  : Colors.grey.shade200,
                              width: isSelected ? 1.5 : 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              // Flag
                              Text(
                                lang["flag"]!,
                                style: const TextStyle(fontSize: 28),
                              ),
                              const SizedBox(width: 16),

                              // Text
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    lang["title"]!,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected
                                          ? primaryRed
                                          : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    lang["subtitle"]!,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),

                              // Checkmark
                              if (isSelected)
                                const Icon(
                                  Icons.check,
                                  color: primaryRed,
                                  size: 24,
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // ─── Continue button ─────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  color: primaryRed,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: primaryRed.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _applyLanguage,
                    child: Center(
                      child: Text(
                        context.formatString(AppLocale.continueLabel, []),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

