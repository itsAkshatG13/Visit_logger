import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'data/sqlite_visit_repository.dart';
import 'presentation/bloc/visits_bloc.dart';
import 'presentation/today.dart';
import 'presentation/shared.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      title: 'Fieldlog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: pine, primary: pine),
        scaffoldBackgroundColor: paper,
        appBarTheme: const AppBarThemeData(
          backgroundColor: paper,
          foregroundColor: pine,
        ),
        inputDecorationTheme: InputDecorationThemeData(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            textStyle: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      home: const Startup(),
    ),
  );
}

class Startup extends StatefulWidget {
  const Startup({super.key});
  @override
  State<Startup> createState() => _StartupState();
}

class _StartupState extends State<Startup> {
  late var database = openVisits('fieldlog.db');
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: database,
    builder: (context, result) {
      if (result.hasData) {
        return BlocProvider(
          create: (_) => VisitsBloc(
            SqliteVisitRepository(result.requireData, StubEndpoint().send),
          ),
          child: const Today(),
        );
      }
      return Scaffold(
        body: Center(
          child: result.hasError
              ? TextButton(
                  onPressed: () =>
                      setState(() => database = openVisits('fieldlog.db')),
                  child: const Text('Couldn’t open local storage. Retry'),
                )
              : const CircularProgressIndicator(),
        ),
      );
    },
  );
}
