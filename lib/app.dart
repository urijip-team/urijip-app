import 'package:material_ui/material_ui.dart';

class UrijipApp extends StatelessWidget {
  const UrijipApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '우리집',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF1A56DB)),
      home: const Scaffold(body: Center(child: Text('우리집'))),
    );
  }
}
