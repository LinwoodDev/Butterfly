import 'package:butterfly/services/recognition/search_preferences.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showSearchOptions(BuildContext context) async {
  final preferences = SearchPreferences.instance;
  final initial = preferences.value;
  var options = initial;
  final result = await showDialog<SearchOptions>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final loc = AppLocalizations.of(context);
        final material = MaterialLocalizations.of(context);
        final tolerance = options.tolerancePercent;
        void update(SearchOptions value) => setState(() => options = value);
        Widget toggle(
          String label,
          bool checked,
          SearchOptions Function(bool) change,
        ) => CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          value: checked,
          onChanged: (value) => update(change(value == true)),
        );
        return AlertDialog(
          title: Text(loc.searchOptions),
          scrollable: true,
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                toggle(
                  loc.searchHandwriting,
                  options.mode != IndexMode.disabled,
                  (enabled) => options.copyWith(
                    mode: !enabled
                        ? IndexMode.disabled
                        : initial.mode == IndexMode.automatic
                        ? IndexMode.automatic
                        : IndexMode.onDemand,
                  ),
                ),
                toggle(
                  loc.searchCaseSensitive,
                  options.caseSensitive,
                  (v) => options.copyWith(caseSensitive: v),
                ),
                toggle(
                  loc.searchNormalize,
                  options.normalize,
                  (v) => options.copyWith(normalize: v),
                ),
                toggle(
                  loc.searchIgnoreAccents,
                  options.ignoreAccents,
                  (v) => options.copyWith(ignoreAccents: v),
                ),
                toggle(
                  loc.searchSimilar,
                  options.fuzzy,
                  (v) => options.copyWith(fuzzy: v),
                ),
                if (options.fuzzy) ...[
                  toggle(
                    loc.searchAllText,
                    options.allText,
                    (v) => options.copyWith(allText: v),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(loc.searchTolerance),
                    trailing: DropdownButton<int>(
                      value: tolerance ?? -1,
                      items: [
                        DropdownMenuItem(value: -1, child: Text(loc.automatic)),
                        for (final percent in SearchOptions.tolerances)
                          DropdownMenuItem(
                            value: percent,
                            child: Text('$percent%'),
                          ),
                      ],
                      onChanged: (value) => update(
                        options.copyWith(
                          tolerancePercent: value == -1 ? null : value,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(material.cancelButtonLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, options),
              child: Text(material.okButtonLabel),
            ),
          ],
        );
      },
    ),
  );
  if (result != null && result != initial) await preferences.update(result);
}
