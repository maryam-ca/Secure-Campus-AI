import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'admin_providers.dart';
import 'admin_student_providers.dart';
import 'book_lock_providers.dart';
import 'issue_report_providers.dart';
import 'librarian_providers.dart';
import 'road_route_provider.dart';
import 'student_providers.dart';

/// Fetches every portal's data again (pull to refresh / the Reload button).
/// Sign-in state is deliberately left alone. Providers that nothing is using
/// are not started by this, and the current data stays on screen while the new
/// data loads.
void reloadPortalData(WidgetRef ref) {
  for (final provider in <ProviderOrFamily>[
    // Admin and Security
    dashboardStatsProvider,
    coursesProvider,
    courseOptionsProvider,
    booksProvider,
    busStopsProvider,
    busAssignmentsProvider,
    campusLocationProvider,
    driverLocationProvider,
    allStudentsProvider,
    accountsByRoleProvider,
    lostCardReportsProvider,
    registeredNameProvider,
    lostCardPhotoProvider,
    studentAccountActiveProvider,
    adminStudentLoansProvider,
    adminStudentBusProvider,
    roadRouteProvider,
    // Library
    librarianBooksProvider,
    activeIssuesProvider,
    bookLockHistoryProvider,
    issueReportsProvider,
    // Student
    studentProfileProvider,
    studentCoursesProvider,
    busAssignmentProvider,
    libraryIssuesProvider,
    studentNotificationsProvider,
  ]) {
    ref.invalidate(provider);
  }
}
