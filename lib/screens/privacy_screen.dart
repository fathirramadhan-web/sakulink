import 'package:material_ui/material_ui.dart';
import 'package:sakulink/l10n/app_strings.dart';
import 'package:sakulink/theme/app_theme.dart';

class PrivacyScreen extends StatelessWidget {
  final AppStrings strings;

  const PrivacyScreen({
    super.key,
    this.strings = const AppStrings('id'),
  });

  @override
  Widget build(BuildContext context) {
    final p = SakuPalette.of(context);
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back_rounded, size: 18, color: p.sage),
                    const SizedBox(width: 6),
                    Text(
                      strings.privacyBackLink,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: p.sage,
                        decoration: TextDecoration.underline,
                        decorationColor: p.sage,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                strings.privacyHeading,
                style: SakuTheme.serif(context, size: 30),
              ),
              const SizedBox(height: 10),
              Text(
                strings.privacyUpdated,
                style: TextStyle(fontSize: 13.5, color: p.muted),
              ),
              const SizedBox(height: 18),
              Text(
                strings.privacyIntro,
                style: TextStyle(fontSize: 15, color: p.ink, height: 1.55),
              ),
              const SizedBox(height: 22),
              Text(
                strings.privacySection1Title,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                strings.privacySection1Body,
                style: TextStyle(fontSize: 15, color: p.ink, height: 1.55),
              ),
              const SizedBox(height: 20),
              Text(
                strings.privacySection2Title,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                strings.privacySection2Body,
                style: TextStyle(fontSize: 15, color: p.ink, height: 1.55),
              ),
              const SizedBox(height: 20),
              Text(
                strings.privacySection3Title,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                strings.privacySection3Body,
                style: TextStyle(fontSize: 15, color: p.ink, height: 1.55),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
