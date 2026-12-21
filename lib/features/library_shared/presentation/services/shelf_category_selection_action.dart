import 'package:y300/features/library_shared/domain/contracts/shelf_selection_action_adapter.dart';
import 'package:y300/features/library_shared/domain/services/shelf_category_assign_use_case.dart';

/// Validates the destination and maps the category use case result for shelves.
Future<SelectionActionOutcome> runShelfCategorySelectionAction(
  SelectionActionExecutionRequest request, {
  required ShelfCategoryAssignUseCase? useCase,
}) async {
  final targetCategoryId = request.targetCategoryId?.trim();
  if (useCase == null) {
    return const SelectionActionOutcome(
      code: SelectionActionOutcomeCode.unsupported,
    );
  }
  if (targetCategoryId == null || targetCategoryId.isEmpty) {
    return const SelectionActionOutcome(
      code: SelectionActionOutcomeCode.missingTargetCategory,
    );
  }
  final result = await useCase.assign(
    workIds: request.workIds,
    sourceCategoryId: request.activeCategoryId,
    targetCategoryId: targetCategoryId,
  );
  final failedCount = result.failedWorkIds.length;
  return SelectionActionOutcome(
    code: failedCount > 0
        ? SelectionActionOutcomeCode.partialFailure
        : SelectionActionOutcomeCode.success,
    changed: result.assignedWorkIds.isNotEmpty,
    succeededCount: result.assignedWorkIds.length,
    failedCount: failedCount,
  );
}
