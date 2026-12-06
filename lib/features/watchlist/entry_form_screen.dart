import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/error_message.dart';
import 'watch_entry.dart';
import 'watch_status.dart';
import 'watchlist_model.dart';

// R24, R25, R26. Creates when entry.id is empty, edits otherwise. Pops with
// the server's answer; the caller awaits pushNamed<WatchEntry> and checks
// null + mounted.
class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({super.key, required this.entry});

  final WatchEntry entry;

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final WatchEntry _initial = widget.entry;
  late final _season = TextEditingController(text: '${_initial.season}');
  late final _episode = TextEditingController(text: '${_initial.episode}');
  late final _total = TextEditingController(
    text: _initial.totalEpisodes?.toString() ?? '',
  );
  late final _rating = TextEditingController(
    text: _initial.rating?.toString() ?? '',
  );
  late final _note = TextEditingController(text: _initial.note);
  late final _startedText = TextEditingController(
    text: _date(_initial.startedAt),
  );
  late final _finishedText = TextEditingController(
    text: _date(_initial.finishedAt),
  );
  late WatchStatus _status = _initial.status;
  late DateTime _startedAt = _initial.startedAt;
  late DateTime? _finishedAt = _initial.finishedAt;
  bool _dirty = false;

  @override
  void dispose() {
    for (final c in [
      _season,
      _episode,
      _total,
      _rating,
      _note,
      _startedText,
      _finishedText,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.select<WatchlistModel, bool>((m) => m.saving);
    return PopScope(
      // A clean form leaves at once; a dirty one asks. Save pops directly
      // with Navigator.pop, which PopScope does not block.
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        if (discard && mounted) Navigator.pop(this.context);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(_initial.showName)),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: _markDirty,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _statusField(),
              _number(_season, 'Season', min: 1),
              _number(_episode, 'Episode', validator: _checkEpisode),
              _number(_total, 'Total episodes', optional: true),
              _number(
                _rating,
                'Rating (1–10)',
                optional: true,
                min: 1,
                max: 10,
              ),
              _dateField(_startedText, 'Started', _pickStarted),
              _dateField(
                _finishedText,
                'Finished',
                _pickFinished,
                onClear: _finishedAt == null ? null : _clearFinished,
                validator: (_) => _finishedAt?.isBefore(_startedAt) ?? false
                    ? 'Cannot be before Started'
                    : null,
              ),
              _text(_note, 'Note', maxLines: 3, action: TextInputAction.done),
              const SizedBox(height: 24),
              _saveButton(saving),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusField() => DropdownButtonFormField<WatchStatus>(
    initialValue: _status,
    decoration: const InputDecoration(labelText: 'Status'),
    items: [
      for (final s in WatchStatus.values)
        DropdownMenuItem(value: s, child: Text(s.name)),
    ],
    onChanged: (s) => _status = s ?? _status,
  );

  // R26: disabled with a small spinner while the request is in flight.
  Widget _saveButton(bool saving) => FilledButton(
    onPressed: saving ? null : _save,
    child: saving
        ? const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Text('Save'),
  );

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Widget _text(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    TextInputAction action = TextInputAction.next,
    TextInputType? keyboard,
    FormFieldValidator<String>? validator,
  }) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      maxLines: maxLines,
      keyboardType: keyboard,
      textInputAction: action,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator: validator,
    ),
  );

  Widget _number(
    TextEditingController controller,
    String label, {
    bool optional = false,
    int min = 0,
    int? max,
    FormFieldValidator<String>? validator,
  }) => _text(
    controller,
    label,
    keyboard: TextInputType.number,
    validator: (text) =>
        _checkNumber(text, optional: optional, min: min, max: max) ??
        validator?.call(text),
  );

  String? _checkEpisode(String? text) {
    final episode = int.tryParse(text?.trim() ?? '');
    final total = int.tryParse(_total.text.trim());
    if (episode != null && total != null && episode > total) {
      return 'More than total episodes';
    }
    return null;
  }

  Widget _dateField(
    TextEditingController controller,
    String label,
    VoidCallback onPick, {
    VoidCallback? onClear,
    FormFieldValidator<String>? validator,
  }) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: TextFormField(
      controller: controller,
      readOnly: true,
      onTap: onPick,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: onClear == null
            ? const Icon(Icons.calendar_today)
            : IconButton(icon: const Icon(Icons.clear), onPressed: onClear),
      ),
    ),
  );

  Future<DateTime?> _pick(DateTime? initial) => showDatePicker(
    context: context,
    initialDate: initial ?? DateTime.now(),
    firstDate: DateTime(1950),
    lastDate: DateTime(2100),
  );

  Future<void> _pickStarted() async {
    final date = await _pick(_startedAt);
    if (date == null) return;
    setState(() {
      _startedAt = date;
      _startedText.text = _date(date);
      _dirty = true;
    });
  }

  Future<void> _pickFinished() async {
    final date = await _pick(_finishedAt);
    if (date == null) return;
    setState(() {
      _finishedAt = date;
      _finishedText.text = _date(date);
      _dirty = true;
    });
  }

  void _clearFinished() => setState(() {
    _finishedAt = null;
    _finishedText.clear();
    _dirty = true;
  });

  Future<bool> _confirmDiscard() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Discard changes?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep editing'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Discard'),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // A new WatchEntry, not copyWith: cleared fields must become null.
    final entry = WatchEntry(
      id: _initial.id,
      showId: _initial.showId,
      showName: _initial.showName,
      posterUrl: _initial.posterUrl,
      status: _status,
      season: int.parse(_season.text.trim()),
      episode: int.parse(_episode.text.trim()),
      totalEpisodes: int.tryParse(_total.text.trim()),
      rating: int.tryParse(_rating.text.trim()),
      startedAt: _startedAt,
      finishedAt: _finishedAt,
      note: _note.text.trim(),
    );
    final model = context.read<WatchlistModel>();
    try {
      final saved = entry.id.isEmpty
          ? await model.create(entry)
          : await model.update(entry);
      if (saved != null && mounted) Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }
}

String? _checkNumber(
  String? text, {
  required bool optional,
  required int min,
  int? max,
}) {
  final value = text?.trim() ?? '';
  if (value.isEmpty) return optional ? null : 'Required';
  final n = int.tryParse(value);
  if (n == null) return 'Whole number';
  if (n < min) return 'At least $min';
  if (max != null && n > max) return 'At most $max';
  return null;
}

String _date(DateTime? date) =>
    date == null ? '' : date.toIso8601String().split('T').first;
