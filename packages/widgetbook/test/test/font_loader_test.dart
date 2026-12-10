import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/src/test/font_loader.dart';

void main() {
  group('fontFamilyNames', () {
    test("registers Widgetbook's Roboto also as Roboto", () {
      expect(
        fontFamilyNames([
          'packages/widgetbook/Roboto',
          'packages/widgetbook/RobotoMono',
          'packages/design_system/Lato',
        ]),
        {
          'packages/widgetbook/Roboto': {
            'packages/widgetbook/Roboto',
            'Roboto',
          },
          'packages/widgetbook/RobotoMono': {'packages/widgetbook/RobotoMono'},
          'packages/design_system/Lato': {'packages/design_system/Lato'},
        },
      );
    });

    test("keeps the app's own Roboto", () {
      expect(
        fontFamilyNames(['Roboto', 'packages/widgetbook/Roboto']),
        {
          'Roboto': {'Roboto'},
          'packages/widgetbook/Roboto': {'packages/widgetbook/Roboto'},
        },
      );
    });
  });
}
