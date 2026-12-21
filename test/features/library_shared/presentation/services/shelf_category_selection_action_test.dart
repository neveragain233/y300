import 'package:flutter_test/flutter_test.dart';
import 'package:y300/features/library_shared/domain/contracts/shelf_selection_action_adapter.dart';
import 'package:y300/features/library_shared/domain/services/shelf_category_assign_use_case.dart';
import 'package:y300/features/library_shared/presentation/services/shelf_category_selection_action.dart';

SelectionActionExecutionRequest _request(String? target) =>
    SelectionActionExecutionRequest(
      actionId: SelectionActionIds.assignCategory,
      workIds: const {'a', 'b'},
      activeCategoryId: 'source',
      targetCategoryId: target,
    );

void main() {
  test('reports unsupported before validating the target', () async {
    final result = await runShelfCategorySelectionAction(
      _request(null),
      useCase: null,
    );

    expect(result.code, SelectionActionOutcomeCode.unsupported);
    expect(result.changed, isFalse);
  });

  test('rejects a missing or blank target without assigning', () async {
    final useCase = _RecordingAssignUseCase();
    for (final target in [null, '  ']) {
      final result = await runShelfCategorySelectionAction(
        _request(target),
        useCase: useCase,
      );

      expect(result.code, SelectionActionOutcomeCode.missingTargetCategory);
      expect(result.changed, isFalse);
    }
    expect(useCase.target, isNull);
  });

  test('trims the target and retains partial failure counts', () async {
    final useCase = _RecordingAssignUseCase();
    final result = await runShelfCategorySelectionAction(
      _request('  archive  '),
      useCase: useCase,
    );

    expect(useCase.target, 'archive');
    expect(result.code, SelectionActionOutcomeCode.partialFailure);
    expect(result.changed, isTrue);
    expect(result.succeededCount, 1);
    expect(result.failedCount, 1);
  });
}

class _RecordingAssignUseCase implements ShelfCategoryAssignUseCase {
  String? target;

  @override
  Future<ShelfCategoryAssignResult> assign({
    required Set<String> workIds,
    required String sourceCategoryId,
    required String targetCategoryId,
  }) async {
    target = targetCategoryId;
    return ShelfCategoryAssignResult(
      assignedWorkIds: const ['a'],
      failedWorkIds: const ['b'],
      targetCategoryId: targetCategoryId,
    );
  }
}
