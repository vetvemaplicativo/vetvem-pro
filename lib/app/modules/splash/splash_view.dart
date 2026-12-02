import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../theme/vv2/vv2_tokens.dart';
import 'splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Vv2.brand,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                color: Vv2.brand,
                borderRadius: BorderRadius.circular(30),
                image: const DecorationImage(
                  image: AssetImage('assets/icons/icon_dark.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('VetVem Pro', style: Vv2.t(30, 38, 800, color: Vv2.onBrand)),
            const SizedBox(height: 6),
            Text('Painel do profissional',
                textAlign: TextAlign.center,
                style: Vv2.t(15, 22, 500, color: Vv2.onBrand)),
            const SizedBox(height: 48),
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.white.withValues(alpha: 0.7)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
