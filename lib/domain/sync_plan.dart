/// Re-exports of the canonical sync planner types so UI code can import
/// `domain/sync_plan.dart` without reaching into the data layer.
///
/// The authoritative definition lives in `data/sync/sync_planner.dart`
/// (owned by sync-specialist) — this file only forwards them.
export 'package:jiragantt/data/sync/sync_planner.dart'
    show SyncAction, SyncPlan, SyncPlanItem;
