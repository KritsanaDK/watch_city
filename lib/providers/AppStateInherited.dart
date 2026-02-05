// dart
import 'package:flutter/widgets.dart';

import '../providers/api_service.dart';

class AppStateInherited extends InheritedWidget {
  final AppState appState;

  const AppStateInherited({
    required this.appState,
    required Widget child,
    Key? key,
  }) : super(key: key, child: child);

  @override
  bool updateShouldNotify(covariant AppStateInherited old) =>
      old.appState != appState;

  static AppStateInherited? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStateInherited>();
}
