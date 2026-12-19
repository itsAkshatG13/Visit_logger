import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/visit.dart';
import 'bloc/visits_bloc.dart';
import 'bloc/visits_event.dart';
import 'bloc/visits_state.dart';
import 'shared.dart';
import 'log_visit.dart';

class Today extends StatefulWidget {
  const Today({super.key});
  @override
  State<Today> createState() => _TodayState();
}

class _TodayState extends State<Today> {
  late final AppLifecycleListener lifecycle;
  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onResume: () =>
          context.read<VisitsBloc>().add(const VisitsRefreshRequested()),
    );
  }

  @override
  void dispose() {
    lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<VisitsBloc>();
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Fieldlog',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Retry sync',
            onPressed: () => bloc.add(const VisitsRefreshRequested()),
            icon: const Icon(Icons.sync_rounded),
          ),
        ],
      ),
      bottomNavigationBar: action(
        FilledButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  BlocProvider.value(value: bloc, child: const LogVisit()),
            ),
          ),
          icon: const Icon(Icons.add),
          label: const Text('Log visit'),
        ),
      ),
      body: BlocBuilder<VisitsBloc, VisitsState>(
        builder: (context, state) {
          final rows = state.visits ?? [];
          final pending = rows.where((r) => !r.synced).length;
          return RefreshIndicator(
            onRefresh: () async {
              final done = bloc.stream.firstWhere((s) => !s.refreshing);
              bloc.add(const VisitsRefreshRequested());
              await done;
            },
            child: ListView(
              padding: const EdgeInsets.all(20),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: pine,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        MaterialLocalizations.of(
                          context,
                        ).formatFullDate(DateTime.now()),
                        style: const TextStyle(color: Color(0xffc0ebcf)),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Today’s visits',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      gap,
                      Text(
                        '${rows.length} logged    •    ${rows.length - pending} synced    •    $pending pending',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                gap,
                if (state.error)
                  const Text('Couldn’t refresh visits. Pull down to retry.')
                else if (state.visits == null)
                  const Center(child: CircularProgressIndicator())
                else if (rows.isEmpty) ...[
                  const SizedBox(height: 50),
                  const Icon(Icons.storefront_outlined, size: 64, color: pine),
                  gap,
                  const Text(
                    'No visits yet',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Log your first shop visit, even offline.',
                    textAlign: TextAlign.center,
                  ),
                ] else if (pending > 0)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Text(
                      'Pending visits are saved on this phone. Sync retries automatically.',
                    ),
                  ),
                for (final row in rows) visitCard(context, row),
              ],
            ),
          );
        },
      ),
    );
  }
}

Widget visitCard(BuildContext context, Visit row) {
  final synced = row.synced;
  final photo = row.photo;
  final time = TimeOfDay.fromDateTime(row.time).format(context);
  final color = synced ? pine : const Color(0xff90500b);
  return Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.square(
              dimension: 56,
              child: photo == null
                  ? const ColoredBox(
                      color: Color(0xffe2efe8),
                      child: Icon(Icons.storefront_outlined, color: pine),
                    )
                  : Image.memory(photo, fit: BoxFit.cover, cacheWidth: 180),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.shop,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text("${row.outcome}  ·  $time"),
                if (row.note != '')
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(row.note),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      synced ? Icons.cloud_done_outlined : Icons.schedule,
                      size: 16,
                      color: color,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      synced ? 'Synced' : 'Pending',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
