import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/error_message.dart';
import 'watch_entry.dart';
import 'watch_status.dart';
import 'watchlist_model.dart';

// Route: Routes.entryForm (registered in main.dart).
// Opened from: WatchlistScreen (tap on an entry); the entry is the route
// argument. An entry with an empty id is created, otherwise edited.
// Leads to: WatchlistModel.create / update, then Navigator.pop(savedEntry);
// the caller awaits pushNamed<WatchEntry> and checks null + mounted (R25).
// R24: Form + validators, controllers disposed, dropdown, date pickers,
// keyboard handled. R25: PopScope. R26: Save disabled while saving.
class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({super.key, required this.entry});

  final WatchEntry entry;

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // One controller per text field (R24). Created in initState, disposed in
  // dispose.
  late final TextEditingController _season;
  late final TextEditingController _episode;
  late final TextEditingController _total;
  late final TextEditingController _rating;
  late final TextEditingController _note;
  late final TextEditingController _startedText;
  late final TextEditingController _finishedText;

  // Values that are not typed: picked from the dropdown / the date pickers.
  late WatchStatus _status;
  late DateTime _startedAt;
  DateTime? _finishedAt;

  // R25: true after the first change; then leaving asks first.
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _season = TextEditingController(text: '${entry.season}');
    _episode = TextEditingController(text: '${entry.episode}');
    _total = TextEditingController(text: entry.totalEpisodes?.toString() ?? '');
    _rating = TextEditingController(text: entry.rating?.toString() ?? '');
    _note = TextEditingController(text: entry.note);
    _startedText = TextEditingController(text: _formatDate(entry.startedAt));
    _finishedText = TextEditingController(text: _formatDate(entry.finishedAt));
    _status = entry.status;
    _startedAt = entry.startedAt;
    _finishedAt = entry.finishedAt;
  }

  @override
  void dispose() {
    _season.dispose();
    _episode.dispose();
    _total.dispose();
    _rating.dispose();
    _note.dispose();
    _startedText.dispose();
    _finishedText.dispose();
    super.dispose();
  }

  // ---- Build ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final saving = context.select<WatchlistModel, bool>((m) => m.saving);
    return PopScope(
      // R25: a clean form leaves at once; a dirty one asks. Save leaves with
      // Navigator.pop, which PopScope does not block, so Save never asks.
      canPop: !_dirty,
      onPopInvokedWithResult: _onPopBlocked,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.entry.showName)),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: _markDirty,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _statusField(),
              _numberField(_season, 'Season', _validateSeason),
              _numberField(_episode, 'Episode', _validateEpisode),
              _numberField(_total, 'Total episodes', _validateTotal),
              _numberField(_rating, 'Rating (1–10)', _validateRating),
              _startedField(),
              _finishedField(),
              _noteField(),
              const SizedBox(height: 24),
              _saveButton(saving),
            ],
          ),
        ),
      ),
    );
  }

  // R24: DropdownButtonFormField for the status.
  Widget _statusField() {
    return DropdownButtonFormField<WatchStatus>(
      initialValue: _status,
      decoration: const InputDecoration(labelText: 'Status'),
      items: [
        for (final status in WatchStatus.values)
          DropdownMenuItem(value: status, child: Text(status.name)),
      ],
      onChanged: (status) {
        if (status != null) _status = status;
      },
    );
  }

  // Season, episode, total episodes, rating: a number keyboard, Next moves on.
  Widget _numberField(
    TextEditingController controller,
    String label,
    FormFieldValidator<String> validator,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        validator: validator,
      ),
    );
  }

  Widget _noteField() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        controller: _note,
        decoration: const InputDecoration(labelText: 'Note'),
        maxLines: 3,
        textInputAction: TextInputAction.done,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
      ),
    );
  }

  // R24: readOnly date fields; a tap opens showDatePicker.
  Widget _startedField() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        controller: _startedText,
        readOnly: true,
        onTap: _pickStarted,
        decoration: const InputDecoration(
          labelText: 'Started',
          suffixIcon: Icon(Icons.calendar_today),
        ),
      ),
    );
  }

  // Finished is optional: when it is set, the icon clears it.
  Widget _finishedField() {
    final Widget icon;
    if (_finishedAt == null) {
      icon = const Icon(Icons.calendar_today);
    } else {
      icon = IconButton(
        icon: const Icon(Icons.clear),
        onPressed: _clearFinished,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        controller: _finishedText,
        readOnly: true,
        onTap: _pickFinished,
        validator: _validateFinished,
        decoration: InputDecoration(labelText: 'Finished', suffixIcon: icon),
      ),
    );
  }

  // R26: disabled with a small spinner while the request is in flight.
  Widget _saveButton(bool saving) {
    if (saving) {
      return const FilledButton(
        onPressed: null,
        child: SizedBox.square(
          dimension: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return FilledButton(onPressed: _save, child: const Text('Save'));
  }

  // ---- Validators (R24): the message appears under the field ---------------

  String? _validateSeason(String? text) {
    return _checkNumber(text, optional: false, min: 1);
  }

  String? _validateEpisode(String? text) {
    final numberError = _checkNumber(text, optional: false, min: 0);
    if (numberError != null) return numberError;
    // Depends on another field: not more episodes than the total.
    final episode = int.tryParse(text?.trim() ?? '');
    final total = int.tryParse(_total.text.trim());
    if (episode != null && total != null && episode > total) {
      return 'More than total episodes';
    }
    return null;
  }

  String? _validateTotal(String? text) {
    return _checkNumber(text, optional: true, min: 0);
  }

  String? _validateRating(String? text) {
    return _checkNumber(text, optional: true, min: 1, max: 10);
  }

  String? _validateFinished(String? text) {
    final finished = _finishedAt;
    if (finished != null && finished.isBefore(_startedAt)) {
      return 'Cannot be before Started';
    }
    return null;
  }

  // Shared by the number fields: empty / not a whole number / out of range.
  String? _checkNumber(
    String? text, {
    required bool optional,
    required int min,
    int? max,
  }) {
    final value = text?.trim() ?? '';
    if (value.isEmpty) {
      if (optional) return null;
      return 'Required';
    }
    final number = int.tryParse(value);
    if (number == null) return 'Whole number';
    if (number < min) return 'At least $min';
    if (max != null && number > max) return 'At most $max';
    return null;
  }

  // ---- Callbacks -----------------------------------------------------------

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<DateTime?> _showPicker(DateTime? initial) {
    return showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
  }

  Future<void> _pickStarted() async {
    final date = await _showPicker(_startedAt);
    if (date == null) return; // the picker was cancelled
    setState(() {
      _startedAt = date;
      _startedText.text = _formatDate(date);
      _dirty = true;
    });
  }

  Future<void> _pickFinished() async {
    final date = await _showPicker(_finishedAt);
    if (date == null) return;
    setState(() {
      _finishedAt = date;
      _finishedText.text = _formatDate(date);
      _dirty = true;
    });
  }

  void _clearFinished() {
    setState(() {
      _finishedAt = null;
      _finishedText.clear();
      _dirty = true;
    });
  }

  // R25: Back was pressed on a dirty form (canPop was false).
  Future<void> _onPopBlocked(bool didPop, Object? result) async {
    if (didPop) return;
    final discard = await _confirmDiscard();
    if (!discard) return;
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<bool> _confirmDiscard() async {
    final answer = await showDialog<bool>(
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
    );
    return answer == true;
  }

  Future<void> _save() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    final entry = _entryFromFields();
    final model = context.read<WatchlistModel>();
    try {
      final WatchEntry? saved;
      if (entry.id.isEmpty) {
        saved = await model.create(entry);
      } else {
        saved = await model.update(entry);
      }
      if (saved == null) return; // nothing was sent (already saving)
      if (!mounted) return;
      Navigator.pop(context, saved); // R25: back to the caller with the result
    } on NotFoundException {
      // F10: the entry was deleted elsewhere; the model already dropped it.
      // Say so and go back to the list (null: nothing was saved).
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This entry is gone: it was deleted')),
      );
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  // A new WatchEntry, not copyWith: cleared fields must become null.
  WatchEntry _entryFromFields() {
    final entry = widget.entry;
    return WatchEntry(
      id: entry.id,
      showId: entry.showId,
      showName: entry.showName,
      posterUrl: entry.posterUrl,
      status: _status,
      season: int.parse(_season.text.trim()),
      episode: int.parse(_episode.text.trim()),
      totalEpisodes: int.tryParse(_total.text.trim()),
      rating: int.tryParse(_rating.text.trim()),
      startedAt: _startedAt,
      finishedAt: _finishedAt,
      note: _note.text.trim(),
    );
  }
}

// "2026-12-06" for the date fields; "" when there is no date.
String _formatDate(DateTime? date) {
  if (date == null) return '';
  return date.toIso8601String().split('T').first;
}
