import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// Enforces the dependency rules in ARCHITECTURE.md.
void main() {
  final imports = <({String from, String to})>[
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart'))
        for (final match in RegExp(
          r'''^(?:import|export)\s+['"]([^'"]+)['"]''',
          multiLine: true,
        ).allMatches(file.readAsStringSync()))
          (
            from: p.posix.joinAll(p.split(p.relative(file.path, from: 'lib'))),
            to: match[1]!.replaceFirst('package:field_visits/', ''),
          ),
  ];

  void forbid(bool Function(String from, String to) broken) => expect(
        [
          for (final i in imports)
            if (broken(i.from, i.to)) '${i.from} imports ${i.to}',
        ],
        isEmpty,
      );

  bool inLayer(String path, String layer) =>
      path.startsWith('features/') && path.split('/')[2] == layer;

  test('the scan finds the code', () => expect(imports, isNotEmpty));

  test('domain is plain Dart and depends on no other layer', () {
    const allowed = [
      'dart:',
      'package:equatable/',
      'core/error/',
      'core/utils/'
    ];
    forbid(
      (from, to) =>
          inLayer(from, 'domain') &&
          !inLayer(to, 'domain') &&
          !allowed.any(to.startsWith),
    );
  });

  test('presentation never imports data', () {
    forbid((from, to) => inLayer(from, 'presentation') && inLayer(to, 'data'));
  });

  test('data never imports presentation', () {
    forbid((from, to) => inLayer(from, 'data') && inLayer(to, 'presentation'));
  });

  test("a feature uses only another feature's domain", () {
    forbid(
      (from, to) =>
          from.startsWith('features/') &&
          to.startsWith('features/') &&
          from.split('/')[1] != to.split('/')[1] &&
          !inLayer(to, 'domain'),
    );
  });

  test('core and features never import what sits above them', () {
    forbid(
        (from, to) => from.startsWith('core/') && to.startsWith('features/'));
    forbid((from, to) =>
        !from.startsWith('app/') &&
        from != 'main.dart' &&
        to.startsWith('app/'));
  });

  test('get_it is used only in app/', () {
    forbid(
      (from, to) =>
          to.startsWith('package:get_it/') && !from.startsWith('app/'),
    );
  });
}
