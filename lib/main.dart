import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/aura_theme.dart';
import 'data/models/app_user.dart';
import 'data/repositories/aura_repository.dart';
import 'data/repositories/firebase_stage3_repository.dart';
import 'ui/admin/admin_shell.dart';
import 'ui/auth/sign_in_screen.dart';
import 'ui/customer/customer_shell.dart';
import 'ui/tailor/tailor_shell.dart';
import 'view_models/aura_app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(AuraWearApp(repository: FirebaseStage3Repository()));
}

class AuraWearApp extends StatelessWidget {
  const AuraWearApp({super.key, required this.repository});

  final AuraRepository repository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuraAppState>(
      create: (_) => AuraAppState(repository: repository),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Aura Wear',
        theme: AuraTheme.buildTheme(),
        home: const RoleAuthGate(),
      ),
    );
  }
}

class RoleAuthGate extends StatelessWidget {
  const RoleAuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuraAppState, AppUser?>((s) => s.currentUser);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      child: switch (user?.role) {
        UserRole.admin => const AdminShell(key: ValueKey('admin_shell')),
        UserRole.tailor => const TailorShell(key: ValueKey('tailor_shell')),
        UserRole.customer =>
          const CustomerShell(key: ValueKey('customer_shell')),
        null => const SignInScreen(key: ValueKey('sign_in')),
      },
    );
  }
}
