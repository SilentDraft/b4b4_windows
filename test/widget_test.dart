import 'package:flutter_test/flutter_test.dart';

import 'package:b4b4_windows/main.dart';

void main() {
  test('Hospital app constructor', () {
    expect(const B4B4HospitalApp().runtimeType.toString(),
        equals('B4B4HospitalApp'));
  });
}
