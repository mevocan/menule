import 'package:flutter/material.dart';

import 'screens/auth_screen.dart';
import 'screens/design_screen.dart';
import 'screens/menu_screen.dart';
import 'session.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final session = Session()..restore();
  runApp(MenuleApp(session: session));
}

class MenuleApp extends StatelessWidget {
  const MenuleApp({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Menüle',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: const Locale('tr'),
      home: ListenableBuilder(
        listenable: session,
        builder: (context, _) {
          if (!session.ready) return const Scaffold(body: Center(child: CircularProgressIndicator(color: C.ink)));
          // Keyed by restaurant so a new sign-in starts from fresh screens.
          if (session.signedIn) return HomeScreen(key: ValueKey(session.restaurant!.id), session: session);
          return AuthScreen(session: session);
        },
      ),
    );
  }
}

/// Menü and Tasarım, the two pages of the web panel, as tabs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.session});

  final Session session;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  bool _leaving = false;

  Future<void> _logout() async {
    setState(() => _leaving = true);
    await widget.session.logout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menüle'),
        actions: [
          TextButton(
            onPressed: _leaving ? null : _logout,
            child: Text(_leaving ? 'Çıkış yapılıyor…' : 'Çıkış yap'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          MenuScreen(session: widget.session),
          DesignScreen(session: widget.session),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.restaurant_menu_outlined), selectedIcon: Icon(Icons.restaurant_menu), label: 'Menü'),
          NavigationDestination(icon: Icon(Icons.palette_outlined), selectedIcon: Icon(Icons.palette), label: 'Tasarım'),
        ],
      ),
    );
  }
}
