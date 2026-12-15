import 'package:material_ui/material_ui.dart';

/// 아직 만들지 않은 화면. 기능을 만들면 각 화면으로 바꾼다.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(child: Text('준비 중입니다.')),
    );
  }
}
