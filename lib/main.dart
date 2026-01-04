import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mayan Wavespell',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const WavespellHomePage(),
    );
  }
}

/// Simple Mayan Wavespell tracker.
/// - 20 glyphs (1..20) mapped to GIFs in res/ as GLYPH{n}.GIF
/// - Wavespell color cycles every 4 glyphs: Red, White, Blue, Yellow.
/// - Start glyph is derived from today's date with a fixed epoch.
class WavespellHomePage extends StatefulWidget {
  const WavespellHomePage({super.key});

  @override
  State<WavespellHomePage> createState() => _WavespellHomePageState();
}

class _WavespellHomePageState extends State<WavespellHomePage> {
  // Calibrate correlation so that 2025-09-12 is Yellow Electric Human (Kin 172)
  static const int _refKin = 172; // Yellow Electric Human
  static final DateTime _refDate = DateTime(2025, 9, 12);

  // Current date (local, date-only). Defaults to today.
  late DateTime _currentDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentDate = DateTime(now.year, now.month, now.day);
  }

  // Gregorian date to JDN (proleptic Gregorian calendar).
  int _jdn(DateTime date) {
    final y = date.year;
    final m = date.month;
    final d = date.day;
    final a = (14 - m) ~/ 12;
    final y2 = y + 4800 - a;
    final m2 = m + 12 * a - 3;
    final jdn =
        d +
        ((153 * m2 + 2) ~/ 5) +
        365 * y2 +
        (y2 ~/ 4) -
        (y2 ~/ 100) +
        (y2 ~/ 400) -
        32045;
    return jdn;
  }

  int _kinFromDate(DateTime date) {
    final j = _jdn(date);
    final jRef = _jdn(_refDate);
    // Compute baseline JDN for Kin 1 using the reference
    final jdnOfKin1 = jRef - (_refKin - 1);
    final kin0 = (j - jdnOfKin1) % 260; // 0..259
    return (kin0 + 260) % 260 + 1; // 1..260
  }

  int _toneFromKin(int kin) => ((kin - 1) % 13) + 1; // 1..13
  int _sealFromKin(int kin) => ((kin - 1) % 20) + 1; // 1..20

  // Color from a seal (4-color cycle: Red, White, Blue, Yellow)
  Color _colorFromSeal(int seal) {
    switch ((seal - 1) % 4) {
      case 0:
        return const Color(0xFFD32F2F); // Red
      case 1:
        return const Color(0xFFF5F5F5); // White
      case 2:
        return const Color(0xFF1E88E5); // Blue
      default:
        return const Color(0xFFFBC02D); // Yellow
    }
  }

  // Slightly smaller icon: cap size based on screen width.
  double _glyphSize(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return w * 0.42; // ~42% of width; feels compact
  }

  String _glyphAssetPathFromSeal(int seal) => 'res/GLYPH$seal.GIF';

  // Tzolkin tone names 1..13
  static const List<String> _toneNames = [
    'Magnetic',
    'Lunar',
    'Electric',
    'Self-Existing',
    'Overtone',
    'Rhythmic',
    'Resonant',
    'Galactic',
    'Solar',
    'Planetary',
    'Spectral',
    'Crystal',
    'Cosmic',
  ];

  // Tzolkin seal names 1..20
  static const List<String> _sealNames = [
    'Dragon',
    'Wind',
    'Night',
    'Seed',
    'Serpent',
    'Worldbridger',
    'Hand',
    'Star',
    'Moon',
    'Dog',
    'Monkey',
    'Human',
    'Skywalker',
    'Wizard',
    'Eagle',
    'Warrior',
    'Earth',
    'Mirror',
    'Storm',
    'Sun',
  ];

  String _toneName(int tone) => _toneNames[(tone - 1) % 13];
  String _sealName(int seal) => _sealNames[(seal - 1) % 20];

  // Color name from seal (based on 4-color cycle by seal index)
  String _colorNameFromSeal(int seal) {
    switch ((seal - 1) % 4) {
      case 0:
        return 'Red';
      case 1:
        return 'White';
      case 2:
        return 'Blue';
      default:
        return 'Yellow';
    }
  }

  void _nextDay() {
    setState(() {
      _currentDate = _currentDate.add(const Duration(days: 1));
    });
  }

  void _prevDay() {
    setState(() {
      _currentDate = _currentDate.subtract(const Duration(days: 1));
    });
  }

  void _gotoToday() {
    final now = DateTime.now();
    setState(() {
      _currentDate = DateTime(now.year, now.month, now.day);
    });
  }

  @override
  Widget build(BuildContext context) {
    final kin = _kinFromDate(_currentDate);
    final tone = _toneFromKin(kin);
    final seal = _sealFromKin(kin);
    // Use the current day's color for background so it matches the day name
    final bg = _colorFromSeal(seal);
    final textColor = (bg.computeLuminance() > 0.6)
        ? Colors.black
        : Colors.white;

    final dateLabel =
        '${_currentDate.year}-${_currentDate.month.toString().padLeft(2, '0')}-${_currentDate.day.toString().padLeft(2, '0')}';
    final wsDay = tone; // day within wavespell is the tone number

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        foregroundColor: textColor,
        title: const Text('Mayan Wavespell'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Today',
            onPressed: _gotoToday,
            icon: const Icon(Icons.today),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      dateLabel,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: textColor.withOpacity(0.9),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Wrap(
                        spacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          _Chip(
                            text: 'Kin $kin',
                            color: textColor.withOpacity(0.14),
                            textColor: textColor,
                          ),
                          _Chip(
                            text: 'Tone $tone',
                            color: textColor.withOpacity(0.14),
                            textColor: textColor,
                          ),
                          _Chip(
                            text: 'Seal $seal',
                            color: textColor.withOpacity(0.14),
                            textColor: textColor,
                          ),
                          _Chip(
                            text: 'Wavespell $wsDay/13',
                            color: textColor.withOpacity(0.14),
                            textColor: textColor,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${_colorNameFromSeal(seal)} ${_toneName(tone)} ${_sealName(seal)}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: textColor.withOpacity(0.9),
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            // BoxShadow(
                            //   color: Colors.black.withOpacity(0.15),
                            //   blurRadius: 16,
                            //   offset: const Offset(0, 8),
                            // ),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          width: _glyphSize(context),
                          height: _glyphSize(context),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              _glyphAssetPathFromSeal(seal),
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stack) => Center(
                                child: Text(
                                  'Missing ${_glyphAssetPathFromSeal(seal)}',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: textColor),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Today: Seal $seal • Tone $tone',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: textColor.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.black.withOpacity(0.35),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _prevDay,
                      icon: const Icon(Icons.chevron_left),
                      label: const Text('Previous'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.black.withOpacity(0.35),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _nextDay,
                      icon: const Icon(Icons.chevron_right),
                      label: const Text('Next'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final Color color;
  final Color textColor;
  const _Chip({
    required this.text,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textColor.withOpacity(0.15)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
