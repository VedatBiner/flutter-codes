import '../screens/home_page.dart';

import '../providers/active_word_count_provider.dart';
import '../providers/item_count_provider.dart';
import '../theme.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WordCountProvider()..updateCount(),
        ),
        ChangeNotifierProvider(create: (_) => ActiveWordCardProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kelimelik v3',
      debugShowCheckedModeBanner: false,
      theme: CustomTheme.theme,
      home: const HomePage(title: 'Kelimelik v3'),
    );
  }
}
