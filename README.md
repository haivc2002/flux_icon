# flux_icon

Use SVG path data on a 24 × 24 grid. Keep the widget key stable when changing icons.

```dart
import 'package:flux_icon/flux_icon.dart';

FluxIcon(selected ? FIcons.person : FIcons.eye, size: 48)
```

Copy the SVG path's `d` value. Join multiple paths with spaces, using an absolute
`M` to start each stroke. Set `width` for the whole icon.
Colors and sizes inherit from IconTheme. The default curve adds a small bounce to the whole icon.
Use Curves.easeInOut for motion without overshoot.

Closed contours pair by area. Open strokes match by position and direction.
When open arcs follow a closed outline, their tips slide along its perimeter.
Unpaired strokes shrink or grow from their centers.

## Navigation and actions

![Navigation and action icons](doc/navigation_icons.png)

- Arrows and chevrons follow the same naming pattern. Use `FIcons.arrow_left`
  or `FIcons.chevron_left` with `left`, `right`, `up` or `down`.
- Common actions include `menu`, `close`, `check`, `minus` and `add`.
  Use `FIcons.add` for a plain plus or `FIcons.plus` for a boxed plus.
- Layout and editing controls include `sort`, `list`, `grid`, `expand`,
  `collapse`, `undo`, `redo` and `drag_handle`.

## Utility icons

![Outline and filled utility icons](doc/utility_icons.png)

The first five columns show `FIcons.car`, `FIcons.dark`, `FIcons.light`,
`FIcons.language` and `FIcons.earth`. Append `_fill` for the solid variant.
The last two icons, `FIcons.auto` and `FIcons.wifi`, each have one style.

## System and action icons

![System and action icons](doc/system_icons.png)

The first row shows `bluetooth`, `fingerprint`, `face_id`, `qr_code`, `refresh`
and `link`. The next two rows show `battery`, `bank`, `credit_card`, `cloud`,
`copy` and `share` in outline and filled styles, such as `FIcons.share_fill`.

## Application icons

The generator is included in `flux_icon`. To generate an app catalog, run
`flutter pub add --dev build_runner` in your app.
Define each icon in a Dart library under `lib/` and give it a public
class with an unnamed const constructor callable without arguments.

```dart
import 'package:flux_icon/flux_icon.dart';

@FIconNamed('order')
class IconOrder extends FluxIconData {
  const IconOrder();

  @override
  String get data => 'M5 3H19V21L12 19L5 21Z M8 8H16';
}
```

Run `dart run build_runner build` after adding or renaming icons, or use
`dart run build_runner watch` during development. Import the generated
catalog wherever you use your app icons. It also exports the Flux Icon API.

```dart
import 'flux_icons.g.dart';

void main() {
  FluxIconsAdditional.initialized(appIcons);
  runApp(const MyApp());
}

Widget orderButton() => FluxIcon(FIcons.ext.order);
```

Names must be unique. For example, `@FIconNamed('orderHistory')` generates
`FIcons.ext.orderHistory`. The spelling `@FluxIconNamed` also works.
For a standalone icon without generation, use `const FluxIcon(IconOrder())`.

## Destination motion

Switching between outline and filled icons adds a jump in either direction.
It peaks at 30% of its duration and settles over the remaining 70%.
The jump lasts 1.6 times the morph duration and overlaps any destination motion.

```dart
FluxIcon(notify ? FIcons.notification : FIcons.person)
```

The bell starts ringing halfway through the morph. Its clapper follows the
housing and settles last. An icon shown on the first build stays still.

To add motion to a custom icon, override the `motion` getter with a `FluxIconMotion`.
The transform receives the destination stroke index and linear progress
from 0 to 1. Return a Matrix4 in the icon's 24-unit grid. Use identity at
the start and end. Both `start` (default 0.5) and `durationFactor` (default 1)
are relative to the morph duration. Without motion, the icon stops when
the morph completes.
