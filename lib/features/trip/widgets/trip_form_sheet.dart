import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/database/database.dart';
import '../../../core/l10n/l10n.dart';
import '../controllers/trips_controller.dart';

/// What the trip form returns: the name, the description (blank when there
/// is none), an optional start date and, for a new trip, the number of days.
class TripFormResult {
  final String title;
  final String description;
  final DateTime? startDate;
  final int dayCount;

  const TripFormResult({required this.title, this.description = '', this.startDate, required this.dayCount});
}

/// Shows the new-trip form, or the edit form when [editing] is given. The day
/// count is only asked for a new trip; afterwards days are added and removed
/// in the planner.
Future<TripFormResult?> showTripForm(BuildContext context, {Trip? editing}) {
  return showModalBottomSheet<TripFormResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => TripFormSheet(editing: editing),
  );
}

class TripFormSheet extends StatefulWidget {
  final Trip? editing;

  const TripFormSheet({super.key, this.editing});

  @override
  State<TripFormSheet> createState() => _TripFormSheetState();
}

class _TripFormSheetState extends State<TripFormSheet> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  DateTime? _startDate;
  int _dayCount = 3;
  String? _titleError;

  bool get _isNew => widget.editing == null;

  @override
  void initState() {
    super.initState();
    final trip = widget.editing;
    _title = TextEditingController(text: trip?.title ?? '');
    _description = TextEditingController(text: trip?.description ?? '');
    _startDate = trip?.startDate == null ? null : DateTime.tryParse(trip!.startDate!);
    if (trip != null) _dayCount = trip.dayCount;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? today,
      firstDate: DateTime(today.year - 5),
      lastDate: DateTime(today.year + 5, 12, 31),
      helpText: context.l10n.tripFormFirstDayHelp,
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  void _submit() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = context.l10n.tripErrorNeedName);
      return;
    }
    Navigator.of(context).pop(
      TripFormResult(
        title: title,
        description: _description.text.trim(),
        startDate: _startDate,
        dayCount: _dayCount,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final start = _startDate;
    final lastDay = start?.add(Duration(days: _dayCount - 1));

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_isNew ? l10n.tripListNewTrip : l10n.tripFormEditTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            key: const Key('tripTitleField'),
            controller: _title,
            autofocus: _isNew,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 80,
            decoration: InputDecoration(
              labelText: l10n.tripFormName,
              hintText: l10n.tripFormNameHint,
              errorText: _titleError,
            ),
            onChanged: (_) {
              if (_titleError != null) setState(() => _titleError = null);
            },
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 4),
          TextField(
            key: const Key('tripDescriptionField'),
            controller: _description,
            textCapitalization: TextCapitalization.sentences,
            keyboardType: TextInputType.multiline,
            minLines: 1,
            maxLines: 4,
            maxLength: TripsController.maxDescriptionLength,
            decoration: InputDecoration(
              labelText: l10n.tripFormDescription,
              hintText: l10n.tripFormDescriptionHint,
            ),
          ),
          const SizedBox(height: 8),
          _FieldRow(
            label: l10n.tripFormStartDate,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('tripStartDateButton'),
                    onPressed: _pickDate,
                    icon: const Icon(Icons.event),
                    label: Text(
                      start == null ? l10n.tripFormDecideLater : DateFormat.yMMMEd(context.dateLocale).format(start),
                    ),
                  ),
                ),
                if (start != null)
                  IconButton(
                    tooltip: l10n.tripFormClearStartDate,
                    onPressed: () => setState(() => _startDate = null),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
          ),
          if (_isNew) ...[
            const SizedBox(height: 12),
            _FieldRow(
              label: l10n.tripFormDays,
              child: Row(
                children: [
                  IconButton.outlined(
                    tooltip: l10n.tripFormOneDayFewer,
                    onPressed: _dayCount > 1 ? () => setState(() => _dayCount--) : null,
                    icon: const Icon(Icons.remove),
                  ),
                  SizedBox(
                    width: 56,
                    child: Text(
                      '$_dayCount',
                      key: const Key('tripDayCount'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  IconButton.outlined(
                    tooltip: l10n.tripFormOneMoreDay,
                    onPressed: _dayCount < TripsController.maxDays
                        ? () => setState(() => _dayCount++)
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            _isNew
                ? lastDay == null
                    ? l10n.tripFormDatesLater
                    : l10n.tripFormEnds(DateFormat.MMMEd(context.dateLocale).format(lastDay))
                : l10n.tripFormDaysInPlanner,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.commonCancel),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: const Key('tripFormSubmit'),
                onPressed: _submit,
                child: Text(_isNew ? l10n.tripFormCreate : l10n.commonSave),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  final String label;
  final Widget child;

  const _FieldRow({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 88,
          child: Text(label, style: theme.textTheme.labelLarge),
        ),
        Expanded(child: child),
      ],
    );
  }
}
