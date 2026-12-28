import 'package:material_ui/material_ui.dart';

/// Cleana green-and-white color palette tokens.
abstract final class AppColors {
  // Brand greens
  static const Color primary = Color(0xFF15803D);
  static const Color primaryDark = Color(0xFF14532D);
  static const Color primaryDeep = Color(0xFF0F4D27);
  static const Color emerald = Color(0xFF16A34A);
  static const Color brightLeaf = Color(0xFF4ADE80);
  static const Color softMint = Color(0xFF86EFAC);
  static const Color mintTint = Color(0xFFDCFCE7);
  static const Color mintSurface = Color(0xFFECFDF3);
  static const Color tealAccent = Color(0xFF0D9488);

  // Light neutrals (white & soft sage)
  static const Color white = Color(0xFFFFFFFF);
  static const Color sageCanvas = Color(0xFFF4FAF6);
  static const Color fieldFill = Color(0xFFEEF7F1);
  static const Color borderLight = Color(0xFFDCEBE1);
  static const Color borderStrong = Color(0xFFC6DDD0);
  static const Color textPrimary = Color(0xFF0F2417);
  static const Color textSecondary = Color(0xFF4B6355);
  static const Color textMuted = Color(0xFF6E8878);

  // Dark neutrals
  static const Color darkCanvas = Color(0xFF0B1510);
  static const Color darkSurface = Color(0xFF122119);
  static const Color darkCard = Color(0xFF182B21);
  static const Color darkBorder = Color(0xFF254032);
  static const Color darkTextPrimary = Color(0xFFECFDF3);
  static const Color darkTextSecondary = Color(0xFFA7C4B4);

  // Semantic accents
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color warningFg = Color(0xFFB45309);
  static const Color error = Color(0xFFB91C1C);
  static const Color errorLight = Color(0xFFEF4444);

  // Brand gradients
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFF166534), primaryDeep],
  );

  static const LinearGradient authHeaderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [emerald, primary, primaryDark],
  );

  static const LinearGradient bannerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [tealAccent, primary, primaryDark],
  );
}
