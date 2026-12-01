import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'storage_helper.dart' as storage;

/// Calm Flat Minimalist Pastel Palette (Soft Dusk Slate & Pastel)
class AppColors {
  static const Color background = Color(0xFF171920); // Soft Dusk Slate
  static const Color railBg = Color(0xFF12141A); // Calm Navigation Rail
  static const Color cardBg = Color(
    0x4D1E212B,
  ); // Translucent Dusk Card
  static const Color cardBgLight = Color(
    0xB3FFFFFF,
  );
  static const Color cardBgSolid = Color(
    0xFF1E212B,
  ); // Solid Dusk Card (dialogs & popups)
  static const Color surfaceElevated = Color(
    0xFF1F222C,
  ); // Flat elevated surface
  static const Color surfaceLight = Color(0xFF262A36);
  static const Color surfaceCallBar = Color(0xFF222733);
  static const Color surfaceInput = Color(0xFF14161D);
  static const Color surfaceConsole = Color(0xFF101218);
  static const Color surfaceDialog = Color(0xFF1B1E27);
  static const Color surfaceOverlay = Color(0x66000000);
  static const Color scrimLight = Color(0x18000000);
  static const Color scrimMedium = Color(0x36000000);

  static const Color accent = Color(0xFF6B69D6); // Calm Pastel Periwinkle
  static const Color accentLight = Color(0xFF9B99F2); // Soft Lavender
  static const Color accentDeep = Color(0xFF5957B8); // Muted Indigo
  static const Color info = Color(
    0xFF72B8E8,
  ); // Soft Sky Pastel (calls / network / info)
  static const Color teal = Color(0xFF66C7B4); // Soft Sage Teal (ИП)
  static const Color seller = Color(
    0xFFB98CF0,
  ); // Pastel Lilac (Селлер / OKVED 47.91)

  // Audio device tokens (soft pastel)
  static const Color bluetooth = Color(0xFF6BA4E8);
  static const Color bluetoothLight = Color(0xFF8ABAF0);
  static const Color bluetoothText = Color(0xFFB3D3F7);
  static const Color wiredAudio = Color(0xFF68C298);
  static const Color wiredAudioLight = Color(0xFF84D4AE);
  static const Color wiredAudioText = Color(0xFFB0E5CC);

  static const Color primary = accent;
  static const Color surface = cardBgSolid;

  static const Color textPrimary = Color(0xFFEDEFF5); // Soft off-white
  static const Color textSecondary = Color(0xFF98A0B3); // Muted cool slate
  static const Color textMuted = Color(0x99EDEFF5);
  static const Color textPrimaryLight = Color(0xFF18191D);
  static const Color textSecondaryLight = Color(0xFF5F6675);

  static const Color border = Color(
    0x16FFFFFF,
  ); // Ultra-thin hairline divider (~8.5% white)
  static const Color borderSubtle = Color(0x10FFFFFF); // 6% white
  static const Color borderLight = Color(0x14000000); // 8% black

  static const Color success = Color(0xFF68C298); // Pastel Mint Green
  static const Color warning = Color(0xFFE6A45C); // Warm Pastel Peach
  static const Color warningAmber = Color(0xFFE09F5A);
  static const Color warningLight = Color(0xFFF0BE86);
  static const Color warningDark = Color(0xFFB3793B);
  static const Color spamWarning = Color(
    0xFFE58265,
  ); // Soft Coral-Peach for spam triggers
  static const Color error = Color(0xFFE66A65); // Soft Coral Red
  static const Color errorSoft = Color(0xFFDC6B67);

  // Message bubbles (Flat pastel contrast)
  static const Color msgSent = Color(0xFF5E5CC4); // Calm Pastel Indigo for sent
  static const Color msgReceived = Color(
    0xFF272B36,
  ); // Muted Dusk Slate for received
  static const Color msgSentLight = Color(0xFF5B5BD6);
  static const Color msgReceivedLight = Color(0xFFF2F3F6);

  // Mesh gradient tokens (Login / Host background)
  static const Color meshPrimary = Color(0x1F6366F1);
  static const Color meshPrimaryZero = Color(0x006366F1);
  static const Color meshSecondary = Color(0x14818CF8);
  static const Color meshSecondaryZero = Color(0x00818CF8);
  static const Color meshTertiary = Color(0x0F4F46E5);
  static const Color meshTertiaryZero = Color(0x004F46E5);

  // Curated flat muted pastel avatar palette
  static const List<List<Color>> avatarPalette = [
    [Color(0xFF6361B8), Color(0xFF6361B8)], // Soft Indigo
    [Color(0xFF4F82B8), Color(0xFF4F82B8)], // Soft Sky Blue
    [Color(0xFF4E9E7B), Color(0xFF4E9E7B)], // Soft Sage Mint
    [Color(0xFF926DB8), Color(0xFF926DB8)], // Soft Lilac
    [Color(0xFFB88454), Color(0xFFB88454)], // Warm Peach
    [Color(0xFF4B9BA8), Color(0xFF4B9BA8)], // Soft Teal
    [Color(0xFFB86377), Color(0xFFB86377)], // Dusty Rose
    [Color(0xFF5C6475), Color(0xFF5C6475)], // Muted Slate
  ];

  static List<Color> avatarGradientFor(String key) {
    final idx = key.hashCode.abs() % avatarPalette.length;
    return avatarPalette[idx];
  }

  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];
}

/// Centralized Typography tokens
class AppTypography {
  static const String? displayFont =
      null; // Uses native system font (SF Pro / Segoe UI / Roboto)
  static const String monoFont = 'monospace';
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];
}

/// Centralized Border Radius tokens
class AppRadii {
  static const double xs = 6.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
}

/// Centralized Theme configuration
class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: AppColors.accent,
      scaffoldBackgroundColor: AppColors.background,
      cardColor: AppColors.cardBg,
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.cardBgSolid,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 0,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: AppColors.textPrimary),
        bodyMedium: TextStyle(color: AppColors.textSecondary),
      ),
      useMaterial3: true,
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: AppColors.accentLight,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      cardColor: AppColors.cardBgLight,
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 16,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: AppColors.textPrimaryLight),
        bodyMedium: TextStyle(color: AppColors.textSecondaryLight),
      ),
      useMaterial3: true,
    );
  }
}

/// Custom Glassmorphic Card utilizing BackdropFilter
class GlassCard extends StatelessWidget {
  final Widget child;
  final double blur;
  final double borderRadius;
  final Color? color;
  final Border? border;
  final List<BoxShadow>? boxShadow;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final Clip clipBehavior;

  const GlassCard({
    super.key,
    required this.child,
    this.blur = 0.0,
    this.borderRadius = 16.0,
    this.color,
    this.border,
    this.boxShadow,
    this.padding,
    this.width,
    this.height,
    this.clipBehavior = Clip.antiAlias,
  });

  // Performance override: can be set to false globally if lagging
  static bool enableBlur = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBgColor =
        color ??
        (isDark
            ? (blur > 0.0 ? AppColors.cardBg : AppColors.surfaceElevated)
            : AppColors.cardBgLight);

    final cardWidget = Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: defaultBgColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border,
        boxShadow: boxShadow ?? const [],
      ),
      child: child,
    );

    if (!enableBlur || blur <= 0.0) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        clipBehavior: clipBehavior,
        child: cardWidget,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      clipBehavior: clipBehavior,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: cardWidget,
      ),
    );
  }
}

/// Sound Effects (SFX) Service
class SfxService {
  static final AudioPlayer _player = AudioPlayer();
  static bool _soundEnabled = false;

  static void init() {
    if (kIsWeb) {
      _soundEnabled = storage.getSoundEnabled();
    }
  }

  static bool get isSoundEnabled => _soundEnabled;

  static void toggleSound(bool enabled) {
    _soundEnabled = enabled;
    if (kIsWeb) {
      storage.setSoundEnabled(enabled);
    }
  }

  static Future<void> playSent() async {
    if (!_soundEnabled) return;
    try {
      await _player.play(AssetSource('sounds/notification.mp3'));
    } catch (_) {
      // Ignore audio errors gracefully (especially browser auto-play blocks)
    }
  }

  static Future<void> playReceived() async {
    if (!_soundEnabled) return;
    try {
      await _player.play(AssetSource('sounds/notification.mp3'));
    } catch (_) {}
  }

  static Future<void> playSuccess() async {
    if (!_soundEnabled) return;
    try {
      await _player.play(AssetSource('sounds/notification.mp3'));
    } catch (_) {}
  }
}

/// Custom painter to draw high-tech dot pattern when background assets are not loaded
class DotPatternPainter extends CustomPainter {
  const DotPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 1.0;

    const spacing = 24.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
