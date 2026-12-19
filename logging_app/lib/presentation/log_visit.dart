import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/visit.dart';
import 'bloc/visits_bloc.dart';
import 'bloc/visits_event.dart';
import 'bloc/visits_state.dart';
import 'shared.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

class LogVisit extends StatefulWidget {
  const LogVisit({super.key});
  @override
  State<LogVisit> createState() => _LogVisitState();
}

class _LogVisitState extends State<LogVisit> {
  final form = GlobalKey<FormState>();
  String shop = '', note = '';
  String? outcome;
  Uint8List? photo;
  bool capturing = false;
  void message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  Future<void> capture() async {
    setState(() => capturing = true);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 78,
        requestFullMetadata: false,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 1500000) {
        message('Photo too large. Please retake it.');
        return;
      }
      photo = bytes;
    } catch (_) {
      if (mounted) {
        message('Couldnot take photo. Check camera access and try again.');
      }
    } finally {
      if (mounted) setState(() => capturing = false);
    }
  }

  void save() {
    if (!form.currentState!.validate()) return;
    context.read<VisitsBloc>().add(
      VisitSubmitted(
        Visit(
          shop: shop.trim(),
          outcome: outcome!,
          note: note.trim(),
          photo: photo,
          time: DateTime.now(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<VisitsBloc, VisitsState>(
    listenWhen: (previous, current) =>
        previous.saveStatus != current.saveStatus,
    listener: (context, state) {
      if (state.saveStatus == SaveStatus.saved) {
        Navigator.pop(context);
      } else if (state.saveStatus == SaveStatus.failed) {
        message('Visit wasnot saved. Check available storage and try again.');
      }
    },
    builder: (context, state) {
      final busy = capturing || state.saveStatus == SaveStatus.saving;
      return PopScope(
        canPop: !busy,
        child: Scaffold(
          appBar: AppBar(title: const Text('Log visit')),
          bottomNavigationBar: action(
            FilledButton(
              onPressed: busy ? null : save,
              child: const Text('Save visit'),
            ),
          ),
          body: AbsorbPointer(
            absorbing: busy,
            child: Form(
              key: form,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextFormField(
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Shop name'),
                    onChanged: (v) => shop = v,
                    validator: (v) =>
                        v!.trim().isEmpty ? 'Enter the shop name' : null,
                  ),
                  gap,
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Outcome'),
                    items: [
                      for (final v in [
                        'Order placed',
                        'Follow up',
                        'No order',
                        'Shop closed',
                      ])
                        DropdownMenuItem(value: v, child: Text(v)),
                    ],
                    onChanged: (v) => outcome = v,
                    validator: (v) => v == null ? 'Choose an outcome' : null,
                  ),
                  gap,
                  TextFormField(
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Note (optional)',
                      alignLabelWithHint: true,
                    ),
                    onChanged: (v) => note = v,
                  ),
                  gap,
                  if (photo != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.memory(
                        photo!,
                        height: 190,
                        fit: BoxFit.cover,
                      ),
                    ),
                  OutlinedButton.icon(
                    onPressed: capture,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(
                      photo == null ? 'Take shop front photo' : 'Retake photo',
                    ),
                  ),
                  if (photo != null)
                    TextButton(
                      onPressed: () => setState(() => photo = null),
                      child: const Text('Remove photo'),
                    ),
                  const Text(
                    'Visits are saved on this phone before syncing.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
