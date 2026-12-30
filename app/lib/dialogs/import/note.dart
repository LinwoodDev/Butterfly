import 'package:material_ui/material_ui.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:material_leap/material_leap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

@immutable
class NoteDialogCallback {
  final Set<String> pageIds, packs;

  const NoteDialogCallback(this.pageIds, this.packs);
}

class NoteImportDialog extends StatefulWidget {
  final List<(String name, String id)> pages;
  final List<String> packs;
  const NoteImportDialog({super.key, required this.pages, required this.packs});

  @override
  State<NoteImportDialog> createState() => _NoteImportDialogState();
}

class _NoteImportDialogState extends State<NoteImportDialog> {
  late final _selectedPages = widget.pages.map((page) => page.$2).toSet();
  final _selectedPacks = <String>{};

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: DefaultTabController(
          length: 2,
          child: Column(
            mainAxisSize: .min,
            children: [
              Header(title: Text(AppLocalizations.of(context).import)),
              TabBar(
                tabs: [
                  HorizontalTab(
                    label: Text(AppLocalizations.of(context).pages),
                    icon: const PhosphorIcon(PhosphorIconsLight.book),
                  ),
                  HorizontalTab(
                    label: Text(AppLocalizations.of(context).packs),
                    icon: const PhosphorIcon(PhosphorIconsLight.package),
                  ),
                ],
              ),
              Flexible(
                child: TabBarView(
                  children: [
                    ListView.builder(
                      itemCount: widget.pages.length,
                      itemBuilder: (context, index) {
                        final (name, id) = widget.pages[index];
                        return CheckboxListTile(
                          value: _selectedPages.contains(id),
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                _selectedPages.add(id);
                              } else {
                                _selectedPages.remove(id);
                              }
                            });
                          },
                          title: Text(name),
                        );
                      },
                    ),
                    ListView.builder(
                      itemCount: widget.packs.length,
                      itemBuilder: (context, index) {
                        var pack = widget.packs[index];
                        return CheckboxListTile(
                          value: _selectedPacks.contains(pack),
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                _selectedPacks.add(pack);
                              } else {
                                _selectedPacks.remove(pack);
                              }
                            });
                          },
                          title: Text(pack),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: .end,
                  children: [
                    TextButton(
                      child: Text(
                        MaterialLocalizations.of(context).cancelButtonLabel,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    ElevatedButton(
                      child: Text(
                        MaterialLocalizations.of(context).okButtonLabel,
                      ),
                      onPressed: () => Navigator.of(
                        context,
                      ).pop(NoteDialogCallback(_selectedPages, _selectedPacks)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
