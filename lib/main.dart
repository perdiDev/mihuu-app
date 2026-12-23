import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/theme/mihuu_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  runApp(const ProviderScope(child: MihuuApp()));
}

class MihuuApp extends StatelessWidget {
  const MihuuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Mihuu',
      debugShowCheckedModeBanner: false,
      theme: MihuuTheme.light,
      routerConfig: appRouter,
    );
  }
}
