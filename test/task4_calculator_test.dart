// ============================================================
// ЗАВДАННЯ 4 — Unit тести + Widget тести
// ============================================================
// Запуск: flutter test test/task4_calculator_test.dart --reporter expanded
//
// Структура:
//   group('Calculator — unit тести')   → 8 тестів (умова: мін. 6)
//   group('CalculatorWidget — widget тести') → 3 тести (умова: мін. 2)

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Імпортуємо наш код — саме так, через назву пакету
import 'package:modular_control_2/task4_calculator_widget.dart';

void main() {
  // ════════════════════════════════════════════════════════════
  // UNIT ТЕСТИ — тестуємо тільки логіку Calculator, без UI
  // Структура кожного тесту: AAA (Arrange → Act → Assert)
  // ════════════════════════════════════════════════════════════

  group('Calculator — unit тести', () {
    late Calculator calc;

    // Arrange: створюємо свіжий калькулятор перед КОЖНИМ тестом
    setUp(() {
      calc = Calculator();
    });

    // ── Тест 1: Додавання двох додатних чисел ────────────────
    test('Додавання двох додатних чисел', () {
      // Act
      final result = calc.add(3.0, 5.0);
      // Assert
      expect(result, equals(8.0));
    });

    // ── Тест 2: Додавання від'ємних чисел ───────────────────
    test('Додавання від\'ємних чисел', () {
      final result = calc.add(-4.0, -6.0);
      expect(result, equals(-10.0));
    });

    // ── Тест 3: Додавання від'ємного і додатного ────────────
    test('Додавання від\'ємного і додатного числа', () {
      final result = calc.add(-3.0, 7.0);
      expect(result, equals(4.0));
    });

    // ── Тест 4: Віднімання ───────────────────────────────────
    test('Віднімання', () {
      final result = calc.subtract(10.0, 4.0);
      expect(result, equals(6.0));
    });

    // ── Тест 5: Множення ────────────────────────────────────
    test('Множення', () {
      final result = calc.multiply(3.0, 4.0);
      expect(result, equals(12.0));
    });

    // ── Тест 6: Ділення ─────────────────────────────────────
    test('Ділення', () {
      final result = calc.divide(10.0, 2.0);
      expect(result, equals(5.0));
    });

    // ── Тест 7: Ділення на нуль → ArgumentError ─────────────
    test('Ділення на нуль кидає ArgumentError', () {
      // throwsA(isA<T>()) перевіряє що кинуто виняток потрібного типу
      expect(
        () => calc.divide(5.0, 0.0),
        throwsA(isA<ArgumentError>()),
      );
    });

    // ── Тест 8: Крайній випадок — множення на нуль ──────────
    test('Множення на нуль дає нуль', () {
      final result = calc.multiply(999.0, 0.0);
      expect(result, equals(0.0));
    });
  }); // кінець group unit тести

  // ════════════════════════════════════════════════════════════
  // WIDGET ТЕСТИ — тестуємо UI CalculatorWidget
  // ════════════════════════════════════════════════════════════

  group('CalculatorWidget — widget тести', () {
    // ── Тест 1: Перевірити що два TextField та кнопка є на екрані
    testWidgets('Два TextField та кнопка "Додати" існують на екрані',
        (WidgetTester tester) async {
      // Arrange + Act: рендеримо віджет
      // MaterialApp обгортка потрібна щоб працювали теми і навігація
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CalculatorWidget(),
          ),
        ),
      );

      // Assert: перевіряємо наявність елементів за Key
      expect(find.byKey(const Key('fieldA')), findsOneWidget);
      expect(find.byKey(const Key('fieldB')), findsOneWidget);
      expect(find.byKey(const Key('btnAdd')), findsOneWidget);
      // Перевіряємо і текст кнопки
      expect(find.text('Додати'), findsOneWidget);
    });

    // ── Тест 2: Після введення чисел і натискання кнопки — результат
    testWidgets(
        'Після введення чисел і натискання кнопки відображається результат',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CalculatorWidget(),
          ),
        ),
      );

      // Act: вводимо числа
      await tester.enterText(find.byKey(const Key('fieldA')), '7');
      await tester.enterText(find.byKey(const Key('fieldB')), '3');

      // Act: натискаємо кнопку
      await tester.tap(find.byKey(const Key('btnAdd')));

      // pump() — перебудовує дерево віджетів після setState()
      await tester.pump();

      // Assert: результат 7 + 3 = 10.0
      expect(find.text('Результат: 10.0'), findsOneWidget);
    });

    // ── Тест 3: Крайній випадок — порожні поля показують помилку
    testWidgets('Порожні поля показують повідомлення про помилку',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CalculatorWidget(),
          ),
        ),
      );

      // Act: натискаємо кнопку без жодного введення
      await tester.tap(find.byKey(const Key('btnAdd')));
      await tester.pump();

      // Assert
      expect(find.text('Помилка: введіть числа'), findsOneWidget);
    });
  }); // кінець group widget тести
}
