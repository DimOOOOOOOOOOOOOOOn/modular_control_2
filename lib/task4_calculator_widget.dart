// ============================================================
// ЗАВДАННЯ 4 — Calculator клас + CalculatorWidget
// ============================================================
// Calculator — точно за умовою (потрібен для тестів)
// CalculatorWidget — повноцінний калькулятор як на смартфоні:
//   - кнопки 0-9 і крапка
//   - операції +  −  ×  ÷
//   - AC, +/-, %
//   - великий дисплей
//   - підтримка ланцюгових обчислень: 2 + 3 × 4

import 'package:flutter/material.dart';

// ── Calculator (точно за умовою, використовується в тестах) ──

class Calculator {
  double add(double a, double b) => a + b;
  double subtract(double a, double b) => a - b;
  double multiply(double a, double b) => a * b;

  double divide(double a, double b) {
    if (b == 0) throw ArgumentError('Ділення на нуль');
    return a / b;
  }
}

// ── CalculatorWidget ──────────────────────────────────────────

class CalculatorWidget extends StatefulWidget {
  const CalculatorWidget({super.key});

  @override
  State<CalculatorWidget> createState() => _CalculatorWidgetState();
}

class _CalculatorWidgetState extends State<CalculatorWidget> {
  final _calc = Calculator();

  String _display = '0'; // число на дисплеї
  double _stored = 0; // перше число
  String _op = ''; // поточна операція
  bool _newNum = false; // після операції починаємо новий ввід
  bool _hasResult = false; // щойно натиснули =

  // ── Ввід цифри ───────────────────────────────────────────

  void _digit(String d) => setState(() {
        if (_newNum || _hasResult) {
          _display = d;
          _newNum = false;
          _hasResult = false;
        } else {
          if (_display.replaceAll(RegExp(r'[.\-]'), '').length >= 9) return;
          _display = (_display == '0') ? d : _display + d;
        }
      });

  // ── Десяткова крапка ─────────────────────────────────────

  void _dot() => setState(() {
        if (_newNum || _hasResult) {
          _display = '0.';
          _newNum = false;
          _hasResult = false;
          return;
        }
        if (!_display.contains('.')) _display += '.';
      });

  // ── Вибрати операцію ─────────────────────────────────────

  void _operation(String op) => setState(() {
        if (_op.isNotEmpty && !_newNum) _applyOp(); // ланцюгові обчислення
        _stored = double.tryParse(_display) ?? 0;
        _op = op;
        _newNum = true;
        _hasResult = false;
      });

  // ── Обрахунок ════════════════════════════════════════════

  void _applyOp() {
    final b = double.tryParse(_display) ?? 0;
    double r;
    try {
      switch (_op) {
        case '+':
          r = _calc.add(_stored, b);
          break;
        case '−':
          r = _calc.subtract(_stored, b);
          break;
        case '×':
          r = _calc.multiply(_stored, b);
          break;
        case '÷':
          r = _calc.divide(_stored, b);
          break;
        default:
          return;
      }
    } on ArgumentError {
      _display = 'Помилка';
      _op = '';
      _newNum = true;
      return;
    }
    _display = _fmt(r);
    _stored = r;
  }

  void _equals() {
    if (_op.isEmpty) return;
    setState(() {
      _applyOp();
      _op = '';
      _newNum = false;
      _hasResult = true;
    });
  }

  // ── Формат числа: 5.0 → "5", 3.14 → "3.14" ──────────────

  String _fmt(double v) {
    if (v.isNaN || v.isInfinite) return 'Помилка';
    final s = v == v.truncateToDouble()
        ? v.toInt().toString()
        : v.toStringAsFixed(8).replaceAll(RegExp(r'0+$'), '');
    return s.length > 12 ? v.toStringAsExponential(4) : s;
  }

  // ── AC / CE ──────────────────────────────────────────────

  void _clear() => setState(() {
        _display = '0';
        _stored = 0;
        _op = '';
        _newNum = false;
        _hasResult = false;
      });

  // ── +/- ──────────────────────────────────────────────────

  void _sign() => setState(() {
        if (_display == '0' || _display == 'Помилка') return;
        _display =
            _display.startsWith('-') ? _display.substring(1) : '-$_display';
      });

  // ── % ────────────────────────────────────────────────────

  void _percent() => setState(() {
        final v = double.tryParse(_display) ?? 0;
        _display = _fmt(v / 100);
      });

  // ── Backspace ────────────────────────────────────────────

  void _back() => setState(() {
        if (_display.length <= 1 || _display == 'Помилка') {
          _display = '0';
        } else {
          _display = _display.substring(0, _display.length - 1);
          if (_display == '-') _display = '0';
        }
      });

  // ══════════════════════════════════════════════════════════
  // UI
  // ══════════════════════════════════════════════════════════

  // Кольори як у iOS калькуляторі
  static const _bg = Color(0xFF000000);
  static const _dispBg = Color(0xFF000000);
  static const _darkBtn = Color(0xFF333333); // цифри
  static const _grayBtn = Color(0xFFA5A5A5); // функції
  static const _orange = Color(0xFFFF9F0A); // операції

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _bg,
      child: SafeArea(
        child: Column(
          children: [
            // ─ Дисплей ─
            _buildDisplay(),
            // ─ Кнопки ─
            Expanded(child: _buildKeypad()),
          ],
        ),
      ),
    );
  }

  // ── Дисплей ──────────────────────────────────────────────

  Widget _buildDisplay() {
    return Container(
      color: _dispBg,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Підрядок: "12 +" або порожньо
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            child: Text(
              _op.isNotEmpty ? '${_fmt(_stored)} $_op' : '',
              key: ValueKey(_op + _stored.toString()),
              style: const TextStyle(color: Colors.grey, fontSize: 22),
            ),
          ),
          const SizedBox(height: 4),
          // Головне число
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              _display,
              key: const Key('result'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 80,
                fontWeight: FontWeight.w200,
                letterSpacing: -2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Клавіатура ───────────────────────────────────────────

  Widget _buildKeypad() {
    // Кожен рядок: [label, тип]  тип: 'n'=цифра, 'f'=функція, 'o'=операція
    final rows = [
      [
        [_display == '0' || _hasResult ? 'AC' : 'C', 'f'],
        ['+/−', 'f'],
        ['%', 'f'],
        ['÷', 'o'],
      ],
      [
        ['7', 'n'],
        ['8', 'n'],
        ['9', 'n'],
        ['×', 'o']
      ],
      [
        ['4', 'n'],
        ['5', 'n'],
        ['6', 'n'],
        ['−', 'o']
      ],
      [
        ['1', 'n'],
        ['2', 'n'],
        ['3', 'n'],
        ['+', 'o']
      ],
      [
        ['0', 'nw'],
        ['.', 'n'],
        ['⌫', 'f'],
        ['=', 'o']
      ],
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        children: rows.map((row) {
          return Expanded(
            child: Row(
              children: row.map((btn) {
                final label = btn[0] as String;
                final type = btn[1] as String;
                final wide = type == 'nw';
                return _buildBtn(label, type.replaceAll('w', ''), wide: wide);
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Одна кнопка ──────────────────────────────────────────

  Widget _buildBtn(String label, String type, {bool wide = false}) {
    Color bg;
    Color fg;

    if (type == 'o') {
      // Якщо ця операція активна — інвертуємо
      final active = _op == label && _newNum;
      bg = active ? Colors.white : _orange;
      fg = active ? _orange : Colors.white;
    } else if (type == 'f') {
      bg = _grayBtn;
      fg = Colors.black;
    } else {
      bg = _darkBtn;
      fg = Colors.white;
    }

    return Expanded(
      flex: wide ? 2 : 1,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: AspectRatio(
          aspectRatio: wide ? 2.1 : 1.0,
          child: GestureDetector(
            onTap: () => _onTap(label),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 80),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(60),
              ),
              alignment: wide ? Alignment.centerLeft : Alignment.center,
              padding: wide ? const EdgeInsets.only(left: 32) : EdgeInsets.zero,
              child: Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: label.length > 1 ? 22 : 30,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Диспетчер натискань ───────────────────────────────────

  void _onTap(String label) {
    switch (label) {
      case 'AC':
      case 'C':
        _clear();
        break;
      case '+/−':
        _sign();
        break;
      case '%':
        _percent();
        break;
      case '⌫':
        _back();
        break;
      case '.':
        _dot();
        break;
      case '=':
        _equals();
        break;
      case '+':
      case '−':
      case '×':
      case '÷':
        _operation(label);
        break;
      default:
        _digit(label);
        break;
    }
  }
}
