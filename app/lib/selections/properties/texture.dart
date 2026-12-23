part of '../selection.dart';

class TexturePropertySelection extends PropertySelection<SurfaceTexture> {
  @override
  List<Widget> build(
    BuildContext context,
    SurfaceTexture texture,
    ValueChanged<SurfaceTexture Function(SurfaceTexture)> onChanged,
  ) => [
    const SizedBox(height: 8),
    ...[
      PatternTemplate.values.where((element) => element.background != .dark),
      PatternTemplate.values.where((element) => element.background == .dark),
    ].map(
      (e) => Wrap(
        alignment: .center,
        children: e.map((template) {
          var created = template.create();
          return BoxTile(
            title: Text(template.getLocalizedName(context), textAlign: .center),
            icon: Image.asset(template.asset, width: 64),
            onTap: () {
              onChanged((_) => created);
            },
            selected: texture == created,
            size: 120,
          );
        }).toList(),
      ),
    ),
    const SizedBox(height: 16),
    TextureView(value: texture, onChanged: onChanged, scrollable: false),
  ];
}
