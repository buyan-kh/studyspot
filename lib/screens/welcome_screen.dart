import 'package:material_ui/material_ui.dart';

import '../data/spot_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final line =
        store.saidGoodbye
            ? 'See you next study session.'
            : 'Find a spot. Feel at home.';
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: Image.asset(
                            'assets/images/logo.png',
                            width: 280,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          line,
                          textAlign: TextAlign.center,
                          style: nunito(
                            size: 16,
                            weight: FontWeight.w700,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(label: 'Continue', onPressed: store.signIn),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
