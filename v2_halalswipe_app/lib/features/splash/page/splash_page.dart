import 'package:flutter/material.dart';
import '../../../core/widgets/halal_wave_background.dart';
import '../controller/splash_controller.dart';
import '../widgets/splash_content_widget.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  late final SplashController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SplashController();
    _controller.init(context);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: HalalWaveBackground(
        mode: WaveThemeMode.dark,
        child: SafeArea(
          child: SplashContentWidget(),
        ),
      ),
    );
  }
}
