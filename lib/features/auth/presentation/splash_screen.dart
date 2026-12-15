import 'package:material_ui/material_ui.dart';

/// 저장된 토큰을 확인하는 동안 보이는 화면.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
