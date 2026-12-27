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
        return AlertDialog(
          title: Text(loc.searchOptions),
          scrollable: true,
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(loc.searchHandwriting),
                  value: options.mode != IndexMode.disabled,
                  onChanged: (value) => update(
                    options.copyWith(
                      mode: value != true
                          ? IndexMode.disabled
                          : initial.mode == IndexMode.automatic
                          ? IndexMode.automatic
                          : IndexMode.onDemand,
                    ),
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(loc.searchCaseSensitive),
                  value: options.caseSensitive,
                  onChanged: (value) =>
                      update(options.copyWith(caseSensitive: value)),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(loc.searchNormalize),
                  value: options.normalize,
                  onChanged: (value) =>
                      update(options.copyWith(normalize: value)),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(loc.searchSimilar),
                  value: options.fuzzy,
                  onChanged: (value) => update(options.copyWith(fuzzy: value)),
                ),
                if (options.fuzzy) ...[
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(loc.searchAllText),
                    value: options.allText,
                    onChanged: (value) =>
                        update(options.copyWith(allText: value)),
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
