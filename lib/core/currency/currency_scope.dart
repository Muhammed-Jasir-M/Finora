import 'package:material_ui/material_ui.dart';
import 'package:finora/core/constants/currencies.dart';

class CurrencyScope extends InheritedWidget {
  const CurrencyScope({
    super.key,
    required this.symbol,
    required super.child,
  });

  final String symbol;

  static String of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CurrencyScope>();
    return scope?.symbol ?? CurrencyOptions.defaultSymbol;
  }

  @override
  bool updateShouldNotify(CurrencyScope oldWidget) {
    return symbol != oldWidget.symbol;
  }
}
