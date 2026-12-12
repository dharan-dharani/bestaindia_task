import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../routes/app_routes.dart';
import '../../view_model/auth_viewmodel.dart';

class UserHomePage extends StatelessWidget {
  const UserHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock_outline),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.changePassword),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthViewModel>().logout();
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            },
          ),
        ],
      ),
      body: const Center(child: Text('Welcome, User!')),
    );
  }
}
