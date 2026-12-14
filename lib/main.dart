import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/data/journal/storage.dart';
import 'package:stenofit/ui/core/design.dart';
import 'package:stenofit/ui/core/journal_view_model.dart';
import 'package:stenofit/ui/core/navigation.dart';
import 'package:stenofit/ui/core/scope.dart';
import 'package:stenofit/ui/features/library/view/library.dart';
import 'package:stenofit/ui/features/onboarding/view/welcome.dart';
import 'package:stenofit/ui/features/premium/view_model/subscription.dart';
import 'package:stenofit/ui/features/progress/view/progress.dart';
import 'package:stenofit/ui/features/settings/view_model/account.dart';
import 'package:stenofit/ui/features/today/view/today.dart';
import 'package:stenofit/ui/features/training/view/plans.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: Boot()));
}

class Boot extends ConsumerWidget {
  const Boot({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(journalProvider);
    return state.when(
      data: (db) => Load(db),
      loading: () =>
          const MaterialApp(home: Center(child: CircularProgressIndicator())),
      error: (_, _) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () => ref.invalidate(journalProvider),
              child: const Text('Retry opening local journal'),
            ),
          ),
        ),
      ),
    );
  }
}

class Load extends StatefulWidget {
  const Load(this.db, {super.key});
  final Journal db;
  @override
  State<Load> createState() => _LoadState();
}

class _LoadState extends State<Load> {
  late final Logbook book;
  @override
  void initState() {
    super.initState();
    book = Logbook(widget.db, widget.db.initial);
  }

  @override
  Widget build(BuildContext context) => StenoApp(book);
}

class StenoApp extends StatefulWidget {
  const StenoApp(this.book, {super.key});
  final Logbook book;
  @override
  State<StenoApp> createState() => _AppState();
}

class _AppState extends State<StenoApp> {
  late final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => const Home())],
  );
  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scope(
    book: widget.book,
    child: Consumer(
      builder: (context, ref, _) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: Brand.name,
        theme: Brand.theme(Brightness.light),
        darkTheme: Brand.theme(Brightness.dark),
        themeMode: switch (ref.watch(
          journalViewModelProvider.select((s) => s.profile.theme),
        )) {
          'Light' => ThemeMode.light,
          'Dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        },
        routerConfig: router,
        builder: (context, child) => Column(
          children: [
            if (ref.watch(journalViewModelProvider.select((s) => s.failed)))
              Material(
                child: SafeArea(
                  child: TextButton(
                    onPressed: () =>
                        ref.read(journalViewModelProvider.notifier).retry(),
                    child: const Text('Changes unsaved • Retry'),
                  ),
                ),
              ),
            Expanded(child: child!),
          ],
        ),
      ),
    ),
  );
}

class Home extends ConsumerWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(accountProvider);
    ref.watch(billingProvider);
    if (!ref.watch(journalViewModelProvider.select((s) => s.profile.intro))) {
      return const Welcome();
    }
    return const TabShell(pages: [Today(), Library(), Train(), Progress()]);
  }
}
