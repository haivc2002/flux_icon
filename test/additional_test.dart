import 'package:flutter_test/flutter_test.dart';
import 'package:flux_icon/flux_icon.dart';

class _Order extends FluxIconData {
  const _Order();

  @override
  String get data => 'M5 3H19V21H5Z';
}

extension _OrderIcons on FluxIconsAdditional {
  _Order get order => FluxIconsAdditional.get<_Order>();
}

void main() {
  test('FIcons.ext resolves the current registration', () {
    addTearDown(() => FluxIconsAdditional.initialized(const []));
    const order = _Order();
    FluxIconsAdditional.initialized(const [order]);
    expect(FluxIcon(FIcons.ext.order).icon, same(order));
    FluxIconsAdditional.initialized(const []);
    expect(() => FIcons.ext.order, throwsStateError);
  });
}
