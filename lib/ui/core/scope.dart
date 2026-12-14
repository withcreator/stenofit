import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stenofit/data/journal/logbook.dart';

/// The native bootstrap and test harness each own one isolated journal.
class Scope extends StatefulWidget {
  final JournalRepository book;
  final Widget child;
  const Scope({super.key, required this.book, required this.child});
  @override
  State<Scope> createState() => _ScopeState();
}

class _ScopeState extends State<Scope> {
  late final ProviderContainer container;
  @override
  void initState() {
    super.initState();
    container = ProviderContainer(
      overrides: [journalRepositoryProvider.overrideWithValue(widget.book)],
    );
  }

  @override
  void dispose() {
    container.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      UncontrolledProviderScope(container: container, child: widget.child);
}
