import 'package:flutter/material.dart';

import 'api_client.dart';

void main() {
  runApp(const Grade99App());
}

class Grade99App extends StatelessWidget {
  const Grade99App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'grade99',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _openDrawer() => _scaffoldKey.currentState?.openDrawer();
  void _goTab(int i) {
    setState(() => _tab = i);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: _openDrawer,
          tooltip: 'Menu',
        ),
        title: InkWell(
          onTap: () => _showChat(context),
          child: const Text('Chat with us'),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: () => _goTab(4),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF1565C0)),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'grade99',
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            ListTile(leading: const Icon(Icons.home), title: const Text('Home'), onTap: () => _goTab(0)),
            ListTile(
              leading: const Icon(Icons.menu_book),
              title: const Text('Recommended Novels'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Recommended Novels — connect to /api/novels/recommend')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Practice history'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Practice history — coming soon')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.insights),
              title: const Text('Performance Analysis'),
              onTap: () => _stub(context),
            ),
            ListTile(
              leading: const Icon(Icons.leaderboard),
              title: const Text('Leaderboard'),
              onTap: () => _stub(context),
            ),
            ListTile(leading: const Icon(Icons.verified), title: const Text('Activation'), onTap: () => _goTab(3)),
            ListTile(leading: const Icon(Icons.chat), title: const Text('Chat with us'), onTap: () => _showChat(context)),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logout — wire to auth')));
              },
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _tab,
        children: const [
          HomeDashboard(),
          ExamsTab(),
          ClassroomsTab(),
          ActivationTab(),
          AccountTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.school_outlined), selectedIcon: Icon(Icons.school), label: 'Exams'),
          NavigationDestination(
            icon: Icon(Icons.class_outlined),
            selectedIcon: Icon(Icons.class_),
            label: 'Classrooms',
          ),
          NavigationDestination(icon: Icon(Icons.verified_outlined), selectedIcon: Icon(Icons.verified), label: 'Activation'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }

  void _stub(BuildContext context) {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Coming soon')));
  }

  void _showChat(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Chat with us', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Connect support email, WhatsApp, or in-app chat backend here.'),
          ],
        ),
      ),
    );
  }
}

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  List<dynamic> _exams = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await fetchExams();
      setState(() {
        _exams = rows;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Dashboard', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Text('Featured exams', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_loading) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
          else if (_error != null)
            Text('Could not load exams: $_error', style: TextStyle(color: Theme.of(context).colorScheme.error))
          else
            ..._exams.map(
              (e) => Card(
                child: ListTile(
                  title: Text('${e['name'] ?? ''}'),
                  subtitle: e['description'] != null ? Text('${e['description']}') : null,
                ),
              ),
            ),
          const SizedBox(height: 24),
          _banner(
            context,
            title: 'The Lekki Headmaster',
            subtitle: 'From recommended novels — summary & notes.',
            color: const Color(0xFF2E7D32),
          ),
          const SizedBox(height: 16),
          _banner(
            context,
            title: 'Study notes',
            subtitle: 'Open classroom study notes for your subject.',
            color: const Color(0xFF6A1B9A),
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Navigate to Classrooms / Study notes API')),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Go unlimited', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const Text(
                    'Get unlimited access to grade99 and over 100,000+ practice questions. '
                    'Subscribe to unlock everything.',
                  ),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: () {}, child: const Text('View plans')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _banner(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(subtitle, style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }
}

class ExamsTab extends StatefulWidget {
  const ExamsTab({super.key});

  @override
  State<ExamsTab> createState() => _ExamsTabState();
}

class _ExamsTabState extends State<ExamsTab> {
  List<dynamic> _exams = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    fetchExams().then((r) => setState(() {
          _exams = r;
          _loading = false;
        })).catchError((_) => setState(() => _loading = false));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _exams.length,
      itemBuilder: (_, i) {
        final e = _exams[i] as Map<String, dynamic>;
        return Card(child: ListTile(title: Text('${e['name'] ?? ''}'), subtitle: Text('${e['description'] ?? ''}')));
      },
    );
  }
}

class ClassroomsTab extends StatelessWidget {
  const ClassroomsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Classrooms', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.new_releases, color: Colors.orange),
            title: const Text('JAMB (new)'),
            subtitle: const Text('Latest syllabus-aligned classroom — study notes & practice.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
        ),
      ],
    );
  }
}

class ActivationTab extends StatelessWidget {
  const ActivationTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Choose a plan', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        _planCard(context, '1 month', '₦2,000', 'Full access for 30 days'),
        _planCard(context, '3 months', '₦3,000', 'Best for term prep'),
        _planCard(context, '1 year', '₦5,000', 'Best value — full year'),
      ],
    );
  }

  Widget _planCard(BuildContext context, String title, String price, String blurb) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(title),
        subtitle: Text('$price — $blurb'),
        trailing: FilledButton(onPressed: () {}, child: const Text('Select')),
      ),
    );
  }
}

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const CircleAvatar(radius: 28, child: Icon(Icons.person, size: 32)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Your profile', style: Theme.of(context).textTheme.titleMedium),
                      const Text('Student account'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        _tile(Icons.person, 'My profile'),
        _tile(Icons.info_outline, 'About us'),
        _tile(Icons.lock_outline, 'Change password'),
        _tile(Icons.logout, 'Logout'),
      ],
    );
  }

  Widget _tile(IconData icon, String label) {
    return Card(
      child: ListTile(leading: Icon(icon), title: Text(label), trailing: const Icon(Icons.chevron_right)),
    );
  }
}
