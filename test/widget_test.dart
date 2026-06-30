// Basic smoke test — verifies that core domain models compile and behave.
import 'package:flutter_test/flutter_test.dart';
import 'package:jiragantt/domain/wbs_row.dart';
import 'package:jiragantt/domain/wbs_tree.dart';

void main() {
  test('WbsTree.build groups by parentKey', () {
    final now = DateTime.now();
    final rows = [
      WbsRow(
        key: 'A-1',
        projectKey: 'A',
        summary: 'Epic',
        issueType: 'Epic',
        status: 'In Progress',
        statusCategory: 'indeterminate',
        updatedRemote: now,
      ),
      WbsRow(
        key: 'A-2',
        projectKey: 'A',
        summary: 'Story',
        issueType: 'Story',
        status: 'To Do',
        statusCategory: 'new',
        parentKey: 'A-1',
        updatedRemote: now,
      ),
    ];
    final tree = WbsTree.build(rows);
    expect(tree.roots.length, 1);
    expect(tree.roots.first.children.length, 1);
    expect(tree.flattenVisible().length, 2);
  });
}
