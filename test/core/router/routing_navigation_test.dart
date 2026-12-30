import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/core/router/go_router/routing_branches.dart';

void main() {
  test('mobile navigation maps Home and Settings in branch order', () {
    const branches = ['home', 'settings'];

    for (final (index, name) in branches.indexed) {
      expect(getNameOfBranch(true, false, index), name);
      expect(getIndexOfBranch(true, false, name), index);
    }
  });

  test('wide navigation maps Home, optional Profiles, and Settings', () {
    const withProfiles = ['home', 'profiles', 'settings'];
    const withoutProfiles = ['home', 'settings'];

    for (final (index, name) in withProfiles.indexed) {
      expect(getNameOfBranch(false, true, index), name);
      expect(getIndexOfBranch(false, true, name), index);
    }

    for (final (index, name) in withoutProfiles.indexed) {
      expect(getNameOfBranch(false, false, index), name);
      expect(getIndexOfBranch(false, false, name), index);
    }
  });
}
