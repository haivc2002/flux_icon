# Flux Icon

**Any icon can morph into any other icon.** Flux Icon animates the transition
whenever you change the icon on the same Flutter widget. Turn headphones into
a music note, a heart into a bell, or your own custom icon into any of the
235 built-in icons. You can mix outline and filled styles in either direction
without defining an animation for each pair.

## Demo

<p align="center">
  <img src="https://raw.githubusercontent.com/haivc2002/flux_icon/main/demo/demo.gif"
       alt="50 pairs of Flux icons morphing between shapes and styles"
       width="680"
       style="border-radius:12px;" />
  <br>
  <b>50 animated icon pairs on a continuous loop</b>
</p>

## Install

```sh
flutter pub add flux_icon
```

```dart
import 'package:flux_icon/flux_icon.dart';

const icon = FluxIcon(FIcons.heart);
```

## Animate a change

Update the icon on the same widget. Keep its key stable so Flutter can animate
from the previous shape. The following button switches between two heart styles.

```dart
import 'package:flutter/material.dart';
import 'package:flux_icon/flux_icon.dart';

class FavoriteButton extends StatefulWidget {
  const FavoriteButton({super.key});

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  bool saved = false;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: saved ? 'Remove from favorites' : 'Add to favorites',
      onPressed: () => setState(() => saved = !saved),
      icon: FluxIcon(
        saved ? FIcons.heart_fill : FIcons.heart,
        size: 32,
        color: Colors.pink,
        duration: const Duration(milliseconds: 420),
      ),
    );
  }
}
```

Size and color follow the surrounding `IconTheme` by default. Use `strokeWidth`
to adjust outline thickness, `curve` to change easing and `semanticLabel` to
describe a standalone icon to screen readers. Some icons add a motion that can
continue after the main transition, such as the swing of `FIcons.notification`.

## Built-in icons

**235 icons** are available through `FIcons`. The catalog includes **135 outline**
and **100 filled** icons. For designs with both styles, append `_fill` to the name.

| Try this transition | From | To |
| --- | --- | --- |
| Outline to outline | `FIcons.headphone` | `FIcons.music` |
| Filled to filled | `FIcons.message_fill` | `FIcons.chart_fill` |
| Outline to filled | `FIcons.bookmark` | `FIcons.bookmark_fill` |
| Show or hide | `FIcons.eye` | `FIcons.eye_slash` |

[Browse all built-in names](lib/f_icons.dart) or type `FIcons.` in your editor.

## Add your own icons

Create a public class with a no-argument const constructor in
`lib/icon_order.dart`. Use SVG path data from the `d` attribute on a 24 × 24 grid.
For multiple strokes, start each path with an absolute `M`.

```dart
import 'package:flux_icon/flux_icon.dart';

@FIconNamed('order')
class IconOrder extends FluxIconData {
  const IconOrder();

  @override
  String get data =>
      'M5 3H19V21L15.5 19L12 21L8.5 19L5 21Z '
      'M8 8H16 M8 12H14';
}
```

Use `const FluxIcon(IconOrder())` directly, or generate a typed shortcut.
Override `width` for a different default stroke thickness. For a solid icon,
provide closed contours and override `bool get filled => true;`.

### Generate FIcons.ext.order

The generator ships with Flux Icon. Run these commands from your app directory.

```sh
flutter pub add --dev build_runner
dart run build_runner build
```

Import the generated catalog in `lib/main.dart`. It also exports the Flux Icon API.
Register the catalog before calling `runApp`.

```dart
import 'package:flutter/material.dart';
import 'flux_icons.g.dart';

void main() {
  FluxIconsAdditional.initialized(appIcons);
  runApp(MaterialApp(
    home: Scaffold(
      body: Center(child: FluxIcon(FIcons.ext.order, semanticLabel: 'Order')),
    ),
  ));
}
```

The annotation supplies the getter name. For example, `@FIconNamed('order')`
creates `FIcons.ext.order`. Use a unique name for each icon. Run the build again
after adding or renaming icons, or use `dart run build_runner watch`.

## Run the example

The [example app](example/lib/main.dart) includes five interactive pairs.
Tap **Custom order** to switch between the generated order icon and a built-in
check mark. From a checkout of this repository, run the following commands.

```sh
cd example
flutter pub get
flutter run -d chrome
```

## Optional IDE previews

**Flux Icon Preview** shows built-in icon shapes on the right side of Dart
completion suggestions. The original field icon stays on the left.
The plugin works independently of the Flutter app. Custom `FIcons.ext`
entries are outside the bundled preview catalog.

In Android Studio or IntelliJ IDEA, open **Settings → Plugins → Marketplace**
and search for **Flux Icon Preview**. Install it if available for your IDE.
The Dart plugin must be enabled.

### Install or update from ZIP

If the latest preview is missing from Marketplace or your IDE has not picked
up the update yet, install the ZIP manually.

1. Open [FluxIconPreview.zip on GitHub](https://github.com/haivc2002/flux_icon_preview/blob/main/FluxIconPreview.zip) and click **Download raw file**. Keep the ZIP intact.
2. Open **Settings → Plugins** in your IDE.
3. Click the gear icon and choose **Install Plugin from Disk…**.
4. Select `FluxIconPreview.zip`, confirm installation and restart the IDE if prompted.
5. Open a Dart file that imports `package:flux_icon/flux_icon.dart` and type
   `FIcons.eye` to see the matching previews.

The preview ZIP targets IntelliJ Platform build 261 or later. Check the build
number under **About** if the IDE reports an incompatible plugin.

## Feedback and icon requests

You can design your own icons for your app. If you’d like to see an icon
in the built-in collection, [open an issue on GitHub](https://github.com/haivc2002/flux_icon/issues/new)
and tell me where you’d use it. A sketch or a reference image is welcome.

If you run into a problem while building with Flux Icon, please share a small
code sample, your Flutter version, and what you expected to happen. For
animation issues, a short screen recording is especially helpful.

Thank you for using [Flux Icon](https://github.com/haivc2002/flux_icon)
and helping me improve it for other Flutter developers!

## License

The original Dart code is available under the [MIT License](LICENSE).
Third-party icon artwork, including designs from [Iconly](https://iconly.pro/),
is excluded from this grant. See the [Iconly licensing guide](https://iconly.pro/pages/licensing-guide)
for the terms that apply to those designs.
