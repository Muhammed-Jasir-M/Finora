import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finora/shared/widgets/floating_button.dart';

void main() {
  testWidgets('primary FAB has a distinct tag and survives a route push',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          floatingActionButton: const MFloatingActionButton(),
          body: Center(
            child: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const Scaffold(
                        floatingActionButton: FloatingActionButton(
                          onPressed: null,
                        ),
                      ),
                    ),
                  );
                },
                child: const Text('push'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('push'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    final fab = tester.widget<FloatingActionButton>(
      find.byType(FloatingActionButton).first,
    );
    expect(fab.heroTag, 'finoraPrimaryFab');
  });
}
