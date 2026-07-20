import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:braindeck/main.dart';

void main() {
  testWidgets('BrainDeck app smoke test', (WidgetTester tester) async {
    const app = FlashcardQuizApp();
    expect(app, isA<StatelessWidget>());
  });
}
