import 'dart:math' as math;

import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Older notes may assign the same document number to several pages.
/// Those pages can still be selected individually by ID.
class PageNumberLookup {
  final _ids = <int, String>{};

  PageNumberLookup(Iterable<(String, int)> pages) {
    final seen = <int>{};
    for (final (id, index) in pages) {
      if (seen.add(index)) {
        _ids[index] = id;
      } else {
        _ids.remove(index);
      }
    }
  }

  List<String>? parse(String value) {
    final indexes = parsePageSelection(
      value,
      _ids.isEmpty ? 0 : _ids.keys.reduce(math.max) + 1,
      availableIndexes: _ids.keys.toSet(),
    );
    return indexes?.map((index) => _ids[index]!).toList();
  }

  String format(Set<String> selected) {
    final indexes = [
      for (final entry in _ids.entries)
        if (selected.contains(entry.value)) entry.key,
    ];
    // Never display a range that only describes part of a manual selection.
    return indexes.length == selected.length
        ? formatPageSelection(indexes)
        : '';
  }
}

class SelectPagesDialog extends StatefulWidget {
  final List<(String name, String id)> pages;
  final Map<String, int>? pageIndices;
  final Iterable<String> initialSelected;

  const SelectPagesDialog({
    super.key,
    required this.pages,
    this.pageIndices,
    this.initialSelected = const [],
  });

  @override
  State<SelectPagesDialog> createState() => _SelectPagesDialogState();
}

class _SelectPagesDialogState extends State<SelectPagesDialog> {
  final Set<String> _selected = {};
  late final PageNumberLookup _pageNumbers;
  late final TextEditingController _rangeController;
  String? _rangeError;

  @override
  void initState() {
    super.initState();
    _pageNumbers = PageNumberLookup([
      for (final (index, page) in widget.pages.indexed)
        (page.$2, _pageIndex(index)),
    ]);
    final pageIds = widget.pages.map((page) => page.$2).toSet();
    _selected.addAll(widget.initialSelected.where(pageIds.contains));
    _rangeController = TextEditingController();
    _syncRangeText();
  }

  @override
  void dispose() {
    _rangeController.dispose();
    super.dispose();
  }

  int _pageIndex(int index) =>
      widget.pageIndices?[widget.pages[index].$2] ?? index;

  void _applyRange(String value) {
    final ids = _pageNumbers.parse(value);
    setState(() {
      _selected.clear();
      if (ids == null) {
        _rangeError = AppLocalizations.of(context).error;
        return;
      }
      _rangeError = null;
      _selected.addAll(ids);
    });
  }

  void _syncRangeText() {
    final text = _pageNumbers.format(_selected);
    if (_rangeController.text == text) return;
    _rangeController.value = TextEditingValue(
      text: text,
      selection: .collapsed(offset: text.length),
    );
  }

  void _updateSelected(void Function() update) {
    setState(() {
      update();
      _rangeError = null;
      _syncRangeText();
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final colorScheme = ColorScheme.of(context);
    final selectionCount = _selected.length;
    final everythingSelected = selectionCount == widget.pages.length;
    return AlertDialog(
      title: Text(loc.selectPages),
      contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      content: SizedBox(
        width: 520,
        height: math.min(MediaQuery.sizeOf(context).height * 0.65, 560),
        child: Column(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: const BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  spacing: 12,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            loc.countPages(selectionCount),
                            style: TextTheme.of(context).titleMedium,
                          ),
                        ),
                        IconButton(
                          icon: PhosphorIcon(
                            everythingSelected
                                ? PhosphorIconsLight.selectionSlash
                                : PhosphorIconsLight.selectionAll,
                          ),
                          tooltip: everythingSelected
                              ? loc.deselect
                              : loc.selectAll,
                          onPressed: () => _updateSelected(() {
                            _selected.clear();
                            if (!everythingSelected) {
                              _selected.addAll(widget.pages.map((e) => e.$2));
                            }
                          }),
                        ),
                      ],
                    ),
                    TextField(
                      controller: _rangeController,
                      decoration: InputDecoration(
                        prefixIcon: const PhosphorIcon(
                          PhosphorIconsLight.listNumbers,
                        ),
                        labelText: loc.pages,
                        hintText: '1-3, 5',
                        errorText: _rangeError,
                        filled: true,
                        isDense: true,
                        suffixIcon: _rangeController.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const PhosphorIcon(PhosphorIconsLight.x),
                                tooltip: MaterialLocalizations.of(context)
                                    .deleteButtonTooltip,
                                onPressed: () =>
                                    _updateSelected(_selected.clear),
                              ),
                      ),
                      onChanged: _applyRange,
                      onSubmitted: _applyRange,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Material(
                type: .transparency,
                child: ListView.separated(
                  itemCount: widget.pages.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final page = widget.pages[index];
                    final id = page.$2;
                    return CheckboxListTile(
                      contentPadding: .zero,
                      title: Text(page.$1.isEmpty ? loc.page : page.$1),
                      subtitle: Text(loc.pageIndex(_pageIndex(index) + 1)),
                      value: _selected.contains(id),
                      onChanged: (v) {
                        _updateSelected(() {
                          if (v == true) {
                            _selected.add(id);
                          } else {
                            _selected.remove(id);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        ElevatedButton(
          onPressed: _rangeError != null || _selected.isEmpty
              ? null
              : () => Navigator.pop(
                  context,
                  widget.pages
                      .where((page) => _selected.contains(page.$2))
                      .map((page) => page.$2)
                      .toList(),
                ),
          child: Text(loc.select),
        ),
      ],
    );
  }
}

String formatPageSelection(Iterable<int> indexes) {
  final sorted = indexes.toSet().toList()..sort();
  if (sorted.isEmpty) return '';
  final ranges = <String>[];
  var start = sorted.first;
  var previous = start;
  for (final index in sorted.skip(1)) {
    if (index == previous + 1) {
      previous = index;
      continue;
    }
    ranges.add(_formatPageRange(start, previous));
    start = previous = index;
  }
  ranges.add(_formatPageRange(start, previous));
  return ranges.join(', ');
}

String _formatPageRange(int start, int end) {
  final first = start + 1;
  final last = end + 1;
  return first == last ? '$first' : '$first-$last';
}

List<int>? parsePageSelection(
  String value,
  int pageCount, {
  Set<int>? availableIndexes,
}) {
  final normalized = value
      .trim()
      .replaceAll('[', '')
      .replaceAll(']', '')
      .replaceAll('\u2013', '-')
      .replaceAll('\u2014', '-');
  if (normalized.isEmpty) return const [];
  final selected = <int>{};
  for (final part in normalized.split(RegExp(r'[,;]'))) {
    final token = part.trim();
    if (token.isEmpty) return null;
    final bounds = token.split('-').map((e) => e.trim()).toList();
    if (bounds.length > 2 || bounds.any((e) => e.isEmpty)) return null;
    final start = int.tryParse(bounds.first);
    final end = int.tryParse(bounds.last);
    if (start == null || end == null) return null;
    if (start < 1 || end < 1 || start > pageCount || end > pageCount) {
      return null;
    }
    final lower = start < end ? start : end;
    final upper = start < end ? end : start;
    for (var index = lower - 1; index < upper; index++) {
      if (availableIndexes != null && !availableIndexes.contains(index)) {
        return null;
      }
      selected.add(index);
    }
  }
  return selected.toList()..sort();
}
