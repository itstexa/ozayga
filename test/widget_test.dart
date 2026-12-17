import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ozayga/main.dart';

void main() {
  testWidgets('chat, sender switch and navigation work', (tester) async {
    await tester.pumpWidget(const OzaygaApp());
    await tester.enterText(find.byKey(const Key('chat-input')), 'Merhaba');
    await tester.tap(find.byTooltip('Gönder'));
    await tester.pumpAndSettle();
    expect(find.text('Merhaba'), findsOneWidget);
    await tester.tap(find.text('Partner'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('chat-input')), 'Selam');
    await tester.tap(find.byTooltip('Gönder'));
    await tester.pumpAndSettle();
    expect(find.text('1 gün'), findsOneWidget);
    await tester.tap(find.text('Görevler'));
    await tester.pumpAndSettle();
    expect(find.text('1/4 görev tamamlandı'), findsOneWidget);
    await tester.tap(find.text('Oyunlar'));
    await tester.pumpAndSettle();
    expect(find.text('XOX'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cell-0')));
    await tester.pumpAndSettle();
    expect(find.text('Sıra: Partner · O'), findsOneWidget);
  });
}
