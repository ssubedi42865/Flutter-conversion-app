// ============================================================
// Measures Converter App
// Course Assignment — Flutter & Dart
//
// Converts between common metric and imperial units:
//   • Weight      : kilograms ↔ pounds ↔ ounces ↔ grams
//   • Distance    : kilometers ↔ miles ↔ yards ↔ feet
//   • Temperature : Celsius ↔ Fahrenheit ↔ Kelvin
// ============================================================

import 'package:flutter/material.dart';

void main() {
  runApp(const MeasuresConverterApp());
}

// ─────────────────────────────────────────────────────────────
// Root Widget
// Sets up MaterialApp and global theme styling
// ─────────────────────────────────────────────────────────────
class MeasuresConverterApp extends StatelessWidget {
  const MeasuresConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Measures Converter',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1976D2),
        ),

        useMaterial3: false,

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1976D2),
          foregroundColor: Colors.white,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
        ),

        inputDecorationTheme: const InputDecorationTheme(
          labelStyle: TextStyle(
            color: Colors.black54,
            fontSize: 13,
          ),

          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.black38),
          ),

          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(
              color: Color(0xFF1976D2),
              width: 2,
            ),
          ),
        ),
      ),

      home: const ConverterScreen(),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Unit Model
//
// Each unit stores:
//   • name   → label shown in dropdowns
//   • toBase → conversion factor to base unit
//
// Base Units:
//   • Weight      → grams
//   • Distance    → meters
//   • Temperature → Celsius (handled separately)
// ─────────────────────────────────────────────────────────────
class Unit {
  final String name;
  final double toBase;

  const Unit({
    required this.name,
    required this.toBase,
  });
}

// ─────────────────────────────────────────────────────────────
// Units grouped by category
// ─────────────────────────────────────────────────────────────
const Map<String, List<Unit>> unitsByCategory = {
  'Weight': [
    Unit(name: 'kilograms', toBase: 1000.0),
    Unit(name: 'grams', toBase: 1.0),
    Unit(name: 'pounds', toBase: 453.592),
    Unit(name: 'ounces', toBase: 28.3495),
  ],

  'Distance': [
    Unit(name: 'kilometers', toBase: 1000.0),
    Unit(name: 'meters', toBase: 1.0),
    Unit(name: 'miles', toBase: 1609.34),
    Unit(name: 'yards', toBase: 0.9144),
    Unit(name: 'feet', toBase: 0.3048),
  ],

  'Temperature': [
    Unit(name: 'Celsius', toBase: 1.0),
    Unit(name: 'Fahrenheit', toBase: 1.0),
    Unit(name: 'Kelvin', toBase: 1.0),
  ],
};

// ─────────────────────────────────────────────────────────────
// Conversion Engine
//
// Handles all conversion logic.
// Stateless helper class.
// ─────────────────────────────────────────────────────────────
class ConversionEngine {
  /// Converts [value] from [fromUnit] to [toUnit]
  /// within the specified [category].
  static double? convert({
    required String category,
    required Unit fromUnit,
    required Unit toUnit,
    required double value,
  }) {
    // Temperature uses special formulas
    if (category == 'Temperature') {
      return _convertTemperature(
        value,
        fromUnit.name,
        toUnit.name,
      );
    }

    // General conversion:
    // value → base unit → target unit
    final double inBase = value * fromUnit.toBase;

    return inBase / toUnit.toBase;
  }

  // ───────────────────────────────────────────────────────────
  // Temperature conversion
  // Uses Celsius as the pivot/base
  // ───────────────────────────────────────────────────────────
  static double _convertTemperature(
    double value,
    String from,
    String to,
  ) {
    // Step 1: Convert source → Celsius
    double celsius;

    switch (from) {
      case 'Fahrenheit':
        celsius = (value - 32) * 5 / 9;
        break;

      case 'Kelvin':
        celsius = value - 273.15;
        break;

      default:
        celsius = value;
    }

    // Step 2: Convert Celsius → target
    switch (to) {
      case 'Fahrenheit':
        return celsius * 9 / 5 + 32;

      case 'Kelvin':
        return celsius + 273.15;

      default:
        return celsius;
    }
  }
}

// ─────────────────────────────────────────────────────────────
// Main Screen
//
// StatefulWidget because UI updates dynamically when:
//   • category changes
//   • dropdown values change
//   • conversion button is pressed
// ─────────────────────────────────────────────────────────────
class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  // ==========================================================
  // State Variables
  // ==========================================================

  // Selected measurement category
  String _selectedCategory = 'Weight';

  // Units available for the selected category
  List<Unit> get _units => unitsByCategory[_selectedCategory]!;

  // Selected source and target units
  late Unit _fromUnit = _units[0];
  late Unit _toUnit = _units[1];

  // Controller for user numeric input
  final TextEditingController _valueController =
      TextEditingController();

  // Displayed conversion result
  String _resultText = '';

  // ==========================================================
  // Lifecycle
  // ==========================================================

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  // ==========================================================
  // Event Handlers
  // ==========================================================

  /// Triggered when category changes
  void _onCategoryChanged(String? newCategory) {
    if (newCategory == null) return;

    setState(() {
      _selectedCategory = newCategory;

      // Reset units
      _fromUnit = _units[0];
      _toUnit = _units[1];

      // Clear previous result
      _resultText = '';
    });
  }

  /// Triggered when Convert button is pressed
  void _onConvert() {
    // Parse user input
    final double? value =
        double.tryParse(_valueController.text.trim());

    // Invalid input
    if (value == null) {
      setState(() {
        _resultText = 'Please enter a valid number.';
      });

      return;
    }

    // Perform conversion
    final double? result = ConversionEngine.convert(
      category: _selectedCategory,
      fromUnit: _fromUnit,
      toUnit: _toUnit,
      value: value,
    );

    // Display formatted result
    setState(() {
      _resultText =
          '${value.toStringAsFixed(1)} ${_fromUnit.name} '
          'are ${result!.toStringAsFixed(3)} ${_toUnit.name}';
    });
  }

  // ==========================================================
  // Build Method
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ── App Bar ───────────────────────────────────────────
      appBar: AppBar(
        title: const Text('Measures Converter'),
      ),

      // ── Screen Background ────────────────────────────────
      backgroundColor: const Color(0xFFFAFAFA),

      // ── Body ─────────────────────────────────────────────
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 24,
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,

          children: [
            // =================================================
            // Category Selector
            // =================================================
            _buildSectionLabel('Category'),

            const SizedBox(height: 6),

            _buildCategoryDropdown(),

            const SizedBox(height: 24),

            // =================================================
            // Value Input
            // =================================================
            _buildSectionLabel('Value'),

            const SizedBox(height: 6),

            TextField(
              controller: _valueController,

              keyboardType:
                  const TextInputType.numberWithOptions(
                decimal: true,
              ),

              style: const TextStyle(
                fontSize: 17,
                color: Color(0xFF212121),
              ),

              decoration: const InputDecoration(
                hintText: 'Enter a number',

                hintStyle: TextStyle(
                  color: Colors.black26,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // =================================================
            // FROM Unit Dropdown
            // =================================================
            _buildSectionLabel('From'),

            const SizedBox(height: 6),

            _buildUnitDropdown(
              selectedUnit: _fromUnit,

              onChanged: (Unit? unit) {
                if (unit != null) {
                  setState(() => _fromUnit = unit);
                }
              },
            ),

            const SizedBox(height: 24),

            // =================================================
            // TO Unit Dropdown
            // =================================================
            _buildSectionLabel('To'),

            const SizedBox(height: 6),

            _buildUnitDropdown(
              selectedUnit: _toUnit,

              onChanged: (Unit? unit) {
                if (unit != null) {
                  setState(() => _toUnit = unit);
                }
              },
            ),

            const SizedBox(height: 32),

            // =================================================
            // Convert Button
            // =================================================
            OutlinedButton(
              onPressed: _onConvert,

              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF212121),

                side: const BorderSide(
                  color: Color(0xFFAAAAAA),
                ),

                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 10,
                ),
              ),

              child: const Text(
                'CONVERT',

                style: TextStyle(
                  fontSize: 14,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: 28),

            // =================================================
            // Result Text
            // =================================================
            if (_resultText.isNotEmpty)
              Text(
                _resultText,

                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF212121),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // Helper Widgets
  // ==========================================================

  /// Reusable section label
  Widget _buildSectionLabel(String text) {
    return Text(
      text,

      textAlign: TextAlign.center,

      style: const TextStyle(
        fontSize: 13,
        color: Colors.black54,
        letterSpacing: 0.2,
      ),
    );
  }

  /// Dropdown for measurement categories
  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedCategory,

      decoration: const InputDecoration(),

      items: unitsByCategory.keys.map(
        (category) {
          return DropdownMenuItem<String>(
            value: category,

            child: Text(
              category,

              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF212121),
              ),
            ),
          );
        },
      ).toList(),

      onChanged: _onCategoryChanged,
    );
  }

  /// Reusable unit dropdown
  Widget _buildUnitDropdown({
    required Unit selectedUnit,
    required ValueChanged<Unit?> onChanged,
  }) {
    return DropdownButtonFormField<Unit>(
      value: selectedUnit,

      decoration: const InputDecoration(),

      items: _units.map(
        (unit) {
          return DropdownMenuItem<Unit>(
            value: unit,

            child: Text(
              unit.name,

              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF212121),
              ),
            ),
          );
        },
      ).toList(),

      onChanged: onChanged,
    );
  }
}

