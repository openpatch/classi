import 'dart:developer' as developer;
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/app_providers.dart';
import '../../core/storage/library_backup_service.dart';
import '../../features/school_years/school_year_switcher.dart';
import '../../features/settings/backup_conflict_screen.dart';
import '../../features/settings/merge_conflicts_screen.dart';
import '../theme/app_ui.dart';
import 'library_health_banner.dart';

class AppScaffold extends ConsumerWidget {
  const AppScaffold({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isExporting = ref.watch(
      appSessionProvider.select((s) => s.isExporting),
    );
    final isBlockingExport = ref.watch(
      appSessionProvider.select((s) => s.isBlockingExport),
    );
    final isWide =
        MediaQuery.sizeOf(context).width > kWideWindowMinWidth ||
        Platform.isWindows;
    final isExtended = MediaQuery.sizeOf(context).width > 1200;
    final selectedIndex = _selectedIndex(context);
    final destinations = [
      _NavigationItem(
        path: '/timetable',
        icon: Icons.calendar_view_week_outlined,
        selectedIcon: Icons.calendar_view_week,
        label: 'timetable',
      ),
      _NavigationItem(
        path: '/groups',
        icon: Icons.groups_outlined,
        selectedIcon: Icons.groups,
        label: 'groups',
      ),
      _NavigationItem(
        path: '/lists',
        icon: Icons.checklist_outlined,
        selectedIcon: Icons.checklist,
        label: 'lists',
      ),
      _NavigationItem(
        path: '/notes',
        icon: Icons.sticky_note_2_outlined,
        selectedIcon: Icons.sticky_note_2,
        label: 'notes',
      ),
      _NavigationItem(
        path: '/settings',
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings,
        label: 'settings',
      ),
    ];

    final theme = Theme.of(context);
    final Widget scaffold;
    if (isWide) {
      scaffold = Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              extended: isExtended,
              labelType: isExtended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              onDestinationSelected: (index) =>
                  context.go(destinations[index].path),
              destinations: [
                for (final destination in destinations)
                  NavigationRailDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.selectedIcon),
                    label: Text(destination.label.tr()),
                  ),
              ],
              leading: SchoolYearSwitcher(extended: isExtended),
              trailing: const Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: _BackupStatusIndicator(dense: true),
                  ),
                ),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                children: [
                  const LibraryHealthBanner(),
                  Expanded(
                    // Lines titles up with the content's edge below them.
                    child: Theme(
                      data: theme.copyWith(
                        appBarTheme: theme.appBarTheme.copyWith(
                          titleSpacing: AppSpacing.xxLarge,
                        ),
                      ),
                      child: child,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      // No AppBar here: every screen inside the shell brings its own, so the
      // year switcher sits in a slim strip below them, the same way the backup
      // indicator sits in one above the navigation bar.
      scaffold = Scaffold(
        body: Column(
          children: [
            const LibraryHealthBanner(),
            Expanded(child: child),
          ],
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(height: 1),
            const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: SchoolYearSwitcher(extended: true),
              ),
            ),
            const _BackupStatusIndicator(dense: false),
            NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) =>
                  context.go(destinations[index].path),
              destinations: [
                for (final destination in destinations)
                  NavigationDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.selectedIcon),
                    label: destination.label.tr(),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    Widget result = scaffold;

    if (isExporting) {
      // The progress line shows for every export, but only one the user is
      // waiting on takes the app away from them: a backup running by itself
      // has no business interrupting a lesson.
      result = Stack(
        children: [
          if (isBlockingExport) AbsorbPointer(child: result) else result,
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(),
          ),
        ],
      );
    }

    return result;
  }

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/groups') || location.startsWith('/students')) {
      return 1;
    }
    if (location.startsWith('/lists')) {
      return 2;
    }
    if (location.startsWith('/notes')) {
      return 3;
    }
    if (location.startsWith('/settings')) {
      return 4;
    }
    return 0;
  }
}

class _NavigationItem {
  const _NavigationItem({
    required this.path,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final String path;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// A small, always-visible WebDAV backup status indicator, shown next to
/// the main navigation on every screen. Tapping it triggers an immediate
/// manual export.
///
/// Only shown once WebDAV auto-export is configured and enabled — this
/// mirrors the "Export now" button already gated the same way in Settings,
/// and stays out of the way for users who haven't set up sync.
class _BackupStatusIndicator extends ConsumerWidget {
  const _BackupStatusIndicator({required this.dense});

  /// `true` renders a compact icon button (for the desktop navigation
  /// rail); `false` renders a full-width tappable strip with a status
  /// label (for the mobile bottom navigation bar).
  final bool dense;

  static const Set<String> _exportErrorCodes = {
    'backup_export_failed',
    'backup_export_busy',
    'backup_export_conflict',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(appSessionProvider);
    if (!session.isWebDavConfigured || !session.webDavAutoExportEnabled) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;
    final isExporting = session.isExporting;
    final hasExportError =
        session.lastBackupMessageIsError &&
        _exportErrorCodes.contains(session.lastBackupMessageCode);

    // A conflict is the one state tapping "export now" cannot clear — it
    // just conflicts again — so it gets its own affordance that opens the
    // resolution screen instead.
    final hasConflict = session.hasPendingSyncConflict;

    final IconData icon;
    final String labelKey;
    final Color color;
    if (isExporting) {
      icon = Icons.cloud_sync_outlined;
      labelKey = 'exporting_backup';
      color = colorScheme.onSurfaceVariant;
    } else if (hasConflict) {
      icon = Icons.sync_problem_outlined;
      labelKey = 'webdav_sync_conflict';
      color = colorScheme.error;
    } else if (hasExportError) {
      icon = Icons.cloud_off_outlined;
      labelKey = session.lastBackupMessageCode!;
      color = colorScheme.error;
    } else if (session.hasPendingAutoImport) {
      icon = Icons.cloud_sync_outlined;
      labelKey = session.isPendingImportMergeable
          ? 'webdav_sync_behind_mergeable'
          : 'webdav_sync_behind';
      color = colorScheme.primary;
    } else {
      icon = Icons.cloud_done_outlined;
      labelKey = 'webdav_sync_current';
      color = colorScheme.primary;
    }

    final iconWidget = isExporting
        ? SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: color),
          )
        : Icon(icon, color: color);

    void Function()? onTap;
    if (!isExporting) {
      onTap = hasConflict
          ? () => _resolveConflict(context, ref)
          : () => _exportNow(context, ref);
    }

    if (dense) {
      return IconButton(
        onPressed: onTap,
        tooltip: labelKey.tr(),
        icon: iconWidget,
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              iconWidget,
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  labelKey.tr(),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: color),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _resolveConflict(BuildContext context, WidgetRef ref) async {
    final session = ref.read(appSessionProvider);
    if (session.mergeConflicts.isNotEmpty) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => const MergeConflictsScreen()),
      );
      return;
    }

    final ({WebDavBackupEntry canonical, WebDavBackupEntry conflict})? lookedUp;
    try {
      lookedUp = await session.pendingConflict();
    } on Object catch (error, stackTrace) {
      // A listing that never arrived says nothing about the conflict, so
      // the indicator has to stay put. Reporting it as resolved here is how
      // an unreachable server used to look like a fixed conflict.
      developer.log(
        'Could not look up the pending conflict',
        name: 'classi.sync',
        error: error,
        stackTrace: stackTrace,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('webdav_sync_offline'.tr())));
      return;
    }

    if (!context.mounted) return;
    final pair = lookedUp;
    if (pair == null) {
      // The listing came back with nothing left to reconcile, and
      // pendingConflict has already cleared this device's conflict state —
      // so the indicator clears along with this message.
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('conflict_resolved'.tr())));
      return;
    }
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BackupConflictScreen(
          canonical: pair.canonical,
          conflict: pair.conflict,
        ),
      ),
    );
  }

  Future<void> _exportNow(BuildContext context, WidgetRef ref) async {
    final session = ref.read(appSessionProvider);
    final errorCode = await session.exportNow();
    if (!context.mounted) return;
    final code =
        errorCode ?? session.lastBackupMessageCode ?? 'backup_exported';
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(code.tr())));
  }
}
