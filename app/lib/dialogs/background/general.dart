part of 'dialog.dart';

class _GeneralBackgroundPropertiesView extends StatefulWidget {
  final ValueChanged<Background> onChanged;

  const _GeneralBackgroundPropertiesView({required this.onChanged});

  @override
  State<_GeneralBackgroundPropertiesView> createState() =>
      _GeneralBackgroundPropertiesViewState();
}

class _GeneralBackgroundPropertiesViewState
    extends State<_GeneralBackgroundPropertiesView> {
  bool _showDark = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _showDark = Theme.of(context).brightness == .dark;
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final patterns = PatternTemplate.values.where((element) {
      if (_showDark) {
        return element.background == .dark;
      } else {
        return element.background != .dark;
      }
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: false,
                label: Text(AppLocalizations.of(context).lightTheme),
                icon: const Icon(PhosphorIconsLight.sun),
              ),
              ButtonSegment(
                value: true,
                label: Text(AppLocalizations.of(context).darkTheme),
                icon: const Icon(PhosphorIconsLight.moon),
              ),
            ],
            selected: {_showDark},
            onSelectionChanged: (newSelection) {
              setState(() {
                _showDark = newSelection.first;
              });
            },
          ),
        ),
        Expanded(
          child: _BackgroundGrid(
            children: [
              ...patterns.map((template) {
                return _BackgroundCard(
                  title: template.getLocalizedName(context),
                  image: AssetImage(template.asset),
                  onTap: () {
                    var created = template.create();
                    widget.onChanged(Background.texture(texture: created));
                  },
                );
              }),
              _BackgroundCard(
                title: AppLocalizations.of(context).image,
                icon: const Icon(PhosphorIconsLight.image, size: 48),
                onTap: () async {
                  final state = context.read<DocumentBloc>().state;
                  if (state is! DocumentLoaded) return;
                  final (result, _, _) = await importFile(context, [
                    AssetFileType.image,
                  ]);
                  if (result == null) return;
                  final dataPath = Uri.dataFromBytes(result).toString();
                  final codec = await ui.instantiateImageCodec(result);
                  try {
                    final frame = await codec.getNextFrame();
                    final image = frame.image;
                    final width = image.width.toDouble(),
                        height = image.height.toDouble();
                    image.dispose();
                    widget.onChanged(
                      ImageBackground(
                        source: dataPath,
                        width: width,
                        height: height,
                      ),
                    );
                  } finally {
                    codec.dispose();
                  }
                },
              ),
              _BackgroundCard(
                title: AppLocalizations.of(context).svg,
                icon: const Icon(
                  PhosphorIconsLight.fileSvg,
                  textDirection: .ltr,
                  size: 48,
                ),
                onTap: () async {
                  final state = context.read<DocumentBloc>().state;
                  if (state is! DocumentLoaded) return;
                  final (result, _, _) = await importFile(context, [
                    AssetFileType.svg,
                  ]);
                  if (result == null) return;
                  final dataPath = Uri.dataFromBytes(result).toString();
                  final contentString = normalizeSvgBytes(result);
                  var info = await vg.loadPicture(
                    SvgStringLoader(contentString),
                    null,
                  );
                  try {
                    final size = info.size;
                    var height = size.height, width = size.width;
                    if (!height.isFinite) height = 0;
                    if (!width.isFinite) width = 0;
                    widget.onChanged(
                      SvgBackground(
                        source: dataPath,
                        width: width,
                        height: height,
                      ),
                    );
                  } finally {
                    info.picture.dispose();
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BackgroundGrid extends StatelessWidget {
  final List<Widget> children;

  const _BackgroundGrid({required this.children});

  @override
  Widget build(BuildContext context) {
    const padding = EdgeInsets.fromLTRB(20, 4, 20, 20);
    const spacing = 16.0;
    const maxWidth = 192.0;
    final style = TextTheme.of(context).titleMedium!;
    final lineHeight =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) *
        (style.height ?? 1);
    // Reserve two lines even when a short label fits on one.
    final labelHeight = 2 * lineHeight.ceil() + 8.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth - padding.horizontal;
        final columns = max(
          1,
          ((width + spacing) / (maxWidth + spacing)).ceil(),
        );
        final cardWidth = (width - spacing * (columns - 1)) / columns;
        return GridView(
          padding: padding,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: cardWidth / kThumbnailRatio + labelHeight,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
          ),
          children: children,
        );
      },
    );
  }
}

class _BackgroundCard extends StatelessWidget {
  final String title;
  final ImageProvider? image;
  final Widget? icon;
  final VoidCallback onTap;

  const _BackgroundCard({
    required this.title,
    this.image,
    this.icon,
    required this.onTap,
  }) : assert(image != null || icon != null);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: .antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        side: BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            AspectRatio(
              aspectRatio: kThumbnailRatio,
              child: image != null
                  ? Image(image: image!, fit: .cover)
                  : Center(child: icon),
            ),
            Expanded(
              child: Center(
                child: Text(
                  title,
                  style: TextTheme.of(context).titleMedium,
                  maxLines: 2,
                  overflow: .ellipsis,
                  textAlign: .center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
