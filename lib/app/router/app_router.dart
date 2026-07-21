import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kharjam/features/category/presentation/pages/category_management_page.dart';
import 'package:kharjam/core/constants/category_type.dart';
import 'package:kharjam/features/expense/presentation/pages/add_expense_page.dart';
import 'package:kharjam/features/expense/presentation/pages/expense_list_page.dart';
import 'package:kharjam/features/report/presentation/pages/category_report_detail_page.dart';
import 'package:kharjam/features/report/presentation/pages/report_page.dart';
import 'package:kharjam/features/report/presentation/models/category_report_args.dart';
import 'package:kharjam/features/settings/presentation/pages/about_page.dart';
import 'package:kharjam/features/settings/presentation/pages/settings_page.dart';
import 'package:kharjam/features/settings/presentation/pages/theme_settings_page.dart';
import 'package:kharjam/shared/widgets/app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    redirect: (context, state) {
      if (state.matchedLocation == '/') return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (_, __) => '/home',
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ExpenseListPage(),
            ),
          ),
          GoRoute(
            path: '/report',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ReportPage(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/categories',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CategoryManagementPage(),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: '/settings/theme',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ThemeSettingsPage(),
      ),
      GoRoute(
        path: '/about',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AboutPage(),
      ),
      GoRoute(
        path: '/report/category/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          final args = state.extra! as CategoryReportArgs;
          return CategoryReportDetailPage(categoryId: id, args: args);
        },
      ),
      GoRoute(
        path: '/add-expense',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final editId = int.tryParse(state.uri.queryParameters['id'] ?? '');
          final kindParam = state.uri.queryParameters['kind'];
          final initialKind = kindParam == 'income'
              ? TransactionKind.income
              : TransactionKind.expense;
          return CustomTransitionPage(
            opaque: false,
            barrierDismissible: true,
            transitionsBuilder: _modalTransition,
            child: AddExpensePage(
              editId: editId,
              initialKind: initialKind,
            ),
          );
        },
      ),
    ],
  );
});

Widget _modalTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final tween = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
      .chain(CurveTween(curve: Curves.easeOutCubic));
  return SlideTransition(
    position: animation.drive(tween),
    child: child,
  );
}
