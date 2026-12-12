import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'routes/app_routes.dart';
import 'pages/auth/login_page.dart';
import 'view_model/auth_viewmodel.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthViewModel(),
      child: MaterialApp(
        title: 'Flutter Demo',
        debugShowCheckedModeBanner: false,
        initialRoute: AppRoutes.login,
        routes: AppRoutes.routes,
        onGenerateRoute: (settings) {
          return MaterialPageRoute(builder: (_) => const LoginPage());
        },
      ),
    );
  }
}
