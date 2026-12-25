import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../models/place_diff.dart';

/// Which side of a [PlaceDiff] is the user's, on the page showing it.
///
/// On a place's page the place is the user's (the diff's local side) and
/// Anitabi the other. On a stop's page the stop is (the diff's remote side)
/// and the library the other.
class CompareSides {
  /// "Your place", "This stop".
  final String mine;

  /// "Anitabi", "Your library".
  final String other;

  /// True when the user's side is the diff's remote side.
  final bool mineIsRemote;

  const CompareSides({required this.mine, required this.other, required this.mineIsRemote});

  static const anitabi = CompareSides(mine: 'Your place', other: 'Anitabi', mineIsRemote: false);
  static const library = CompareSides(mine: 'This stop', other: 'Your library', mineIsRemote: true);

  String? mineValue(PlaceFieldDiff d) => mineIsRemote ? d.remoteValue : d.localValue;
  String? otherValue(PlaceFieldDiff d) => mineIsRemote ? d.localValue : d.remoteValue;

  /// Compass direction from the user's side to the other side. The diff
  /// measures from its local side to its remote side.
  String? directionToOther(PlaceFieldDiff d) => d.direction == null
      ? null
      : mineIsRemote
          ? _opposite[d.direction!] ?? d.direction
          : d.direction;

  static const _opposite = {'N': 'S', 'NE': 'SW', 'E': 'W', 'SE': 'NW', 'S': 'N', 'SW': 'NE', 'W': 'E', 'NW': 'SE'};
}

String _distance(double meters) => meters < 1000 ? '${meters.round()} m' : '${(meters / 1000).toStringAsFixed(1)} km';

String _directionLabel(String dir, AppLocalizations? l10n) => switch (dir) {
      'N' => l10n?.compareDirN ?? 'N',
      'NE' => l10n?.compareDirNE ?? 'NE',
      'E' => l10n?.compareDirE ?? 'E',
      'SE' => l10n?.compareDirSE ?? 'SE',
      'S' => l10n?.compareDirS ?? 'S',
      'SW' => l10n?.compareDirSW ?? 'SW',
      'W' => l10n?.compareDirW ?? 'W',
      'NW' => l10n?.compareDirNW ?? 'NW',
      _ => dir,
    };

String _fieldNoun(PlaceFieldType field, AppLocalizations? l10n) => switch (field) {
      PlaceFieldType.name => l10n?.compareNounName ?? 'name',
      PlaceFieldType.location => l10n?.compareFieldLocation ?? 'location',
      PlaceFieldType.description => l10n?.compareNounDescription ?? 'description',
      PlaceFieldType.address => l10n?.compareNounAddress ?? 'address',
      PlaceFieldType.businessHours => l10n?.compareNounOpeningHours ?? 'opening hours',
      PlaceFieldType.contactInfo => l10n?.compareNounContact ?? 'contact',
      PlaceFieldType.accessTips => l10n?.compareNounAccessTips ?? 'way to get there',
      PlaceFieldType.links => l10n?.compareNounLinks ?? 'links',
      PlaceFieldType.sourceUrl => l10n?.compareNounSourceUrl ?? 'source link',
    };

String _fieldLabelText(PlaceFieldDiff diff, AppLocalizations? l10n) {
  if (l10n == null) return diff.fieldLabel;
  return switch (diff.field) {
    PlaceFieldType.name => l10n.compareFieldName,
    PlaceFieldType.location => l10n.compareFieldLocation,
    PlaceFieldType.description => l10n.compareFieldDescription,
    PlaceFieldType.address => l10n.compareFieldAddress,
    PlaceFieldType.businessHours => l10n.compareFieldOpeningHours,
    PlaceFieldType.contactInfo => l10n.compareFieldContact,
    PlaceFieldType.accessTips => l10n.compareFieldGettingThere,
    PlaceFieldType.links => l10n.compareFieldLinks,
    PlaceFieldType.sourceUrl => l10n.compareFieldSourceLink,
  };
}

String _mineLabel(CompareSides sides, AppLocalizations? l10n) => sides.mineIsRemote
    ? (l10n?.compareSideThisStop ?? sides.mine)
    : (l10n?.compareSideYourPlace ?? sides.mine);

String _otherLabel(CompareSides sides, AppLocalizations? l10n) => sides.mineIsRemote
    ? (l10n?.compareSideYourLibrary ?? sides.other)
    : sides.other;

/// The hint's one line: "Anitabi moved this spot 120 m SE",
/// "Your library has a different note", "Anitabi has 3 changes to this spot".
String compareHintText(PlaceDiff diff, CompareSides sides, {AppLocalizations? l10n}) {
  final other = _otherLabel(sides, l10n);
  final location = diff.locationDiff;
  final others = diff.differences.where((d) => d.field != PlaceFieldType.location).toList();
  final String lead;
  if (location != null) {
    final dir = sides.directionToOther(location);
    final localizedDir = dir == null ? '' : _directionLabel(dir, l10n);
    final where = '${_distance(location.distanceMeters ?? 0)} $localizedDir'.trim();
    lead = sides.mineIsRemote
        ? (l10n?.compareHintPuts(other, where) ?? '$other puts this spot $where')
        : (l10n?.compareHintMoved(other, where) ?? '$other moved this spot $where');
    if (others.isEmpty) return lead;
    if (others.length == 1) {
      final noun = _fieldNoun(others.single.field, l10n);
      return l10n?.compareHintWithOneMore(lead, noun) ?? '$lead, and a different $noun';
    }
    return l10n?.compareHintWithMore(lead, others.length) ?? '$lead, and ${others.length} more differences';
  }
  if (others.length == 1) {
    final noun = _fieldNoun(others.single.field, l10n);
    return l10n?.compareHintDifferentField(other, noun) ?? '$other has a different $noun';
  }
  return sides.mineIsRemote
      ? (l10n?.compareHintDiffersIn(other, others.length) ?? '$other differs in ${others.length} things')
      : (l10n?.compareHintHasChanges(other, others.length) ?? '$other has ${others.length} changes to this spot');
}

/// One tappable line under a page's title when the other version of the
/// place differs. Opens [showCompareSheet].
class PlaceCompareHint extends StatelessWidget {
  final PlaceDiff diff;
  final CompareSides sides;
  final VoidCallback onTap;

  const PlaceCompareHint({super.key, required this.diff, required this.sides, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Material(
      color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: const Key('placeCompareHint'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(diff.hasLocationMoved ? Icons.wrong_location_outlined : Icons.compare_arrows, size: 20, color: theme.colorScheme.onSecondaryContainer),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  compareHintText(diff, sides, l10n: l10n),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSecondaryContainer),
                ),
              ),
              Text(l10n.compareButton, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSecondaryContainer)),
              Icon(Icons.chevron_right, size: 20, color: theme.colorScheme.onSecondaryContainer),
            ],
          ),
        ),
      ),
    );
  }
}

/// What a Keep mine or Use this did: null when it worked, else the message.
typedef CompareAction = Future<String?> Function(PlaceFieldDiff d);

/// The side-by-side: each field that differs, the user's value next to the
/// other one, with **Keep mine** and **Use this**. Without [onUse] (a viewer
/// of a shared trip) only Keep mine is offered. Closes when every field is
/// answered.
Future<void> showCompareSheet(
  BuildContext context, {
  required PlaceDiff diff,
  required CompareSides sides,
  required CompareAction onKeep,
  CompareAction? onUse,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CompareSheet(diff: diff, sides: sides, onKeep: onKeep, onUse: onUse),
  );
}

class _CompareSheet extends StatefulWidget {
  final PlaceDiff diff;
  final CompareSides sides;
  final CompareAction onKeep;
  final CompareAction? onUse;

  const _CompareSheet({required this.diff, required this.sides, required this.onKeep, this.onUse});

  @override
  State<_CompareSheet> createState() => _CompareSheetState();
}

class _CompareSheetState extends State<_CompareSheet> {
  late final List<PlaceFieldDiff> _left = [...widget.diff.differences];
  PlaceFieldType? _busy;

  Future<void> _answer(PlaceFieldDiff d, CompareAction action) async {
    setState(() => _busy = d.field);
    final error = await action(d);
    if (!mounted) return;
    setState(() {
      _busy = null;
      if (error == null) _left.remove(d);
    });
    if (error != null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(error)));
    } else if (_left.isEmpty) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final sides = widget.sides;
    final title = sides.mineIsRemote ? l10n.compareSheetTitleStopLibrary : l10n.compareSheetTitlePlaceAnitabi;
    final explain = widget.onUse == null
        ? l10n.compareSheetViewerOnly
        : (sides.mineIsRemote ? l10n.compareSheetExplainStopLibrary : l10n.compareSheetExplainPlaceAnitabi);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              explain,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            for (final d in _left) ...[
              _FieldRow(
                diff: d,
                sides: sides,
                busy: _busy == d.field,
                onKeep: _busy != null ? null : () => _answer(d, widget.onKeep),
                onUse: widget.onUse == null || _busy != null ? null : () => _answer(d, widget.onUse!),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  final PlaceFieldDiff diff;
  final CompareSides sides;
  final bool busy;
  final VoidCallback? onKeep;
  final VoidCallback? onUse;

  const _FieldRow({required this.diff, required this.sides, required this.busy, this.onKeep, this.onUse});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isLocation = diff.field == PlaceFieldType.location;
    final other = _otherLabel(sides, l10n);
    final mine = _mineLabel(sides, l10n);
    final dir = sides.directionToOther(diff);
    final localizedDir = dir == null ? '' : _directionLabel(dir, l10n);
    final where = isLocation && diff.distanceMeters != null
        ? '${_distance(diff.distanceMeters!)} $localizedDir'.trim()
        : '';
    Widget value(String title, String? text) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text(
                  text ?? l10n.compareNothing,
                  maxLines: 8,
                  overflow: TextOverflow.ellipsis,
                  style: text == null
                      ? theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic, color: theme.colorScheme.onSurfaceVariant)
                      : theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        );
    return Column(
      key: Key('compareRow-${diff.field.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_fieldLabelText(diff, l10n), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        if (isLocation && diff.distanceMeters != null)
          Text(
            sides.mineIsRemote
                ? l10n.compareLocationStopFromLibrary(other, where)
                : l10n.compareLocationPlaceFromAnitabi(other, where),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        const SizedBox(height: 6),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              value(mine, sides.mineValue(diff)),
              const SizedBox(width: 8),
              value(other, sides.otherValue(diff)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (busy) const Padding(padding: EdgeInsets.all(8), child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))),
            TextButton(key: Key('keepMine-${diff.field.name}'), onPressed: onKeep, child: Text(l10n.compareKeepMine)),
            if (onUse != null || busy) ...[
              const SizedBox(width: 4),
              FilledButton.tonal(key: Key('useThis-${diff.field.name}'), onPressed: onUse, child: Text(l10n.compareUseThis)),
            ],
          ],
        ),
      ],
    );
  }
}
