import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'clay.dart';
import 'pages.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Keluarga Kita',
        debugShowCheckedModeBanner: false,
        theme: clayTheme(),
        home: const Shell(),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  final store = Store()..load();
  int tab = 0;

  static const _tabs = [
    (Icons.home_rounded, 'Beranda'),
    (Icons.receipt_long_rounded, 'Catatan'),
    (Icons.savings_rounded, 'Target'),
    (Icons.family_restroom_rounded, 'Keluarga'),
  ];

  void _add() => switch (tab) {
        2 => showSheet(context, (_) => GoalSheet(store)),
        3 => showSheet(context, (_) => MemberSheet(store)),
        _ => showSheet(context, (_) => TxnSheet(store)),
      };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final pages = [HomePage(store), TxnPage(store), GoalPage(store), MemberPage(store)];
        return Scaffold(
          extendBody: true,
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFE6F4), Color(0xFFEFE4FF)],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: store.loading
                      ? const Center(child: CircularProgressIndicator(color: C.grape))
                      : store.error != null
                          ? ErrorView(store.error!, store.load)
                          : pages[tab],
                ),
              ),
            ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
          floatingActionButton: store.error != null || store.loading
              ? null
              : ClayButton(
                  switch (tab) { 2 => 'Target baru', 3 => 'Tambah anggota', _ => 'Catat uang' },
                  icon: Icons.add_rounded,
                  color: C.pink,
                  onTap: _add,
                ),
          bottomNavigationBar: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Clay(
                  radius: 32,
                  padding: const EdgeInsets.all(8),
                  child: Row(children: [
                    for (var i = 0; i < _tabs.length; i++) Expanded(child: _navItem(i)),
                  ]),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _navItem(int i) {
    final (icon, label) = _tabs[i];
    final sel = tab == i;
    final inner = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: sel ? C.ink : C.inkSoft),
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? C.ink : C.inkSoft)),
      ]),
    );
    if (sel) {
      return Clay(color: C.pink, radius: 24, padding: EdgeInsets.zero, label: label, onTap: () {}, child: inner);
    }
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => setState(() => tab = i), child: inner),
    );
  }
}
