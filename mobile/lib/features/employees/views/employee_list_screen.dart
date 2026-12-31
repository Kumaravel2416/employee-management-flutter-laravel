import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/cubit/theme_cubit.dart';
import '../../../core/theme/cubit/theme_state.dart';
import '../../../core/utils/widget_keys.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../injection.dart';
import '../bloc/employee_bloc.dart';
import '../bloc/employee_event.dart';
import '../bloc/employee_state.dart';
import '../cubit/employee_filter_cubit.dart';
import '../cubit/employee_filter_state.dart';
import '../models/employee_model.dart';
import '../models/employee_summary.dart';
import '../widgets/employee_card.dart';
import '../widgets/employee_details_view.dart';
import '../widgets/employee_empty_states.dart';
import '../widgets/employee_filter_chips.dart';
import '../widgets/employee_grid_layout.dart';
import '../widgets/employee_loading_placeholder.dart';
import '../widgets/employee_search_bar.dart';
import '../widgets/employee_sort_menu.dart';
import '../widgets/employee_summary_section.dart';

/// The employee list screen - the app's single page (SPEC.md §3, §7).
///
/// MVVM wiring: this file is pure View. It provides the ViewModels
/// ([EmployeeBloc] and [EmployeeFilterCubit] from `getIt`), renders their
/// state and forwards user intents back as events. It never imports Dio or
/// the repository; the data chain is
/// Screen -> Bloc -> Repository -> ApiService -> Laravel controller.
///
/// Widget tests pump this screen with mocked repositories registered in
/// `getIt` (loading, empty, error/retry, highlight and layout cases).
class EmployeeListScreen extends StatelessWidget {
  /// Creates the screen.
  const EmployeeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              getIt<EmployeeBloc>()..add(const EmployeeLoadRequested()),
        ),
        BlocProvider(create: (_) => getIt<EmployeeFilterCubit>()),
      ],
      child: const EmployeeListScaffold(),
    );
  }
}

/// Scaffold with app bar (theme toggle) and the state-driven body.
class EmployeeListScaffold extends StatelessWidget {
  /// Creates the scaffold.
  const EmployeeListScaffold({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employees'),
        actions: [
          BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              final isDark = themeState.themeMode == ThemeMode.dark;

              return IconButton(
                key: themeToggleButtonKey,
                icon: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                ),
                tooltip: isDark
                    ? 'Switch to light theme'
                    : 'Switch to dark theme',
                onPressed: () => context.read<ThemeCubit>().toggleTheme(),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<EmployeeBloc, EmployeeState>(
        builder: (context, employeeState) {
          return switch (employeeState) {
            EmployeeInitial() || EmployeeLoading() => const _LoadingBody(),
            EmployeeEmpty() => buildEmptyEmployeesState(
              onRetry: () => context.read<EmployeeBloc>().add(
                const EmployeeRetryRequested(),
              ),
            ),
            EmployeeError(:final message) => AppErrorView(
              message: message,
              onRetry: () => context.read<EmployeeBloc>().add(
                const EmployeeRetryRequested(),
              ),
            ),
            EmployeeLoaded(:final employees) => _LoadedBody(
              employees: employees,
            ),
          };
        },
      ),
    );
  }
}

/// Shimmer body for the loading state; mirrors the final grid shape.
class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final edgePadding = constraints.maxWidth < Breakpoints.mediumMin
            ? EmployeeGridLayout.compactHorizontalPadding
            : EmployeeGridLayout.wideHorizontalPadding;
        final layout = EmployeeGridLayout.resolve(
          availableWidth: constraints.maxWidth,
          windowWidth: constraints.maxWidth,
          textScaler: MediaQuery.textScalerOf(context),
        );

        return Padding(
          padding: EdgeInsets.fromLTRB(
            edgePadding,
            AppSpacing.md,
            edgePadding,
            AppSpacing.md,
          ),
          child: EmployeeLoadingPlaceholder(gridColumns: layout.columns),
        );
      },
    );
  }
}

/// Loaded body: summary, search, chips + sort, then the responsive grid.
///
/// StatefulWidget solely to own the search [TextEditingController]; all
/// business behaviour stays in the blocs.
class _LoadedBody extends StatefulWidget {
  const _LoadedBody({required this.employees});

  /// Full employee list from `EmployeeLoaded` (before filters).
  final List<Employee> employees;

  @override
  State<_LoadedBody> createState() => _LoadedBodyState();
}

class _LoadedBodyState extends State<_LoadedBody> {
  final TextEditingController _searchController = TextEditingController();

  /// Fallback bound for pull-to-refresh completion when the refreshed data
  /// is identical and bloc therefore emits no new state: the spinner must
  /// never hang, and five seconds comfortably covers a slow request.
  static const Duration refreshCompletionFallback = Duration(seconds: 5);

  @override
  void dispose() {
    _searchController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Raw window width decides the column class; the grid itself may be
        // capped and centred by _CenteredContent on desktop widths.
        final windowWidth = constraints.maxWidth;
        // One edge padding for the summary, search, chips and grid rows so
        // everything stays left-aligned with the cards below.
        final edgePadding = windowWidth < Breakpoints.mediumMin
            ? EmployeeGridLayout.compactHorizontalPadding
            : EmployeeGridLayout.wideHorizontalPadding;
        // Tablets and desktops have room to seat the search field and the
        // status chips on one line; phones stack them into two.
        final isWide = windowWidth >= Breakpoints.mediumMin;

        return _CenteredContent(
          width: windowWidth,
          child: BlocBuilder<EmployeeFilterCubit, EmployeeFilterState>(
            builder: (context, filterState) {
              final visibleEmployees = filterState.applyTo(widget.employees);
              final summary = EmployeeSummary.fromEmployees(widget.employees);

              // Everything below the static app bar scrolls as one surface:
              // summary, search, chips and grid share a single scroll view,
              // so pull-to-refresh works from any position.
              return RefreshIndicator(
                onRefresh: () => _handleRefresh(context),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          edgePadding,
                          AppSpacing.md,
                          edgePadding,
                          0,
                        ),
                        child: EmployeeSummarySection(summary: summary),
                      ),
                      if (isWide)
                        Padding(
                          // Equal space above and below the search field.
                          padding: EdgeInsets.fromLTRB(
                            edgePadding,
                            AppSpacing.md,
                            edgePadding,
                            AppSpacing.md,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 5,
                                child: _buildSearchField(filterState),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                flex: 6,
                                child: _buildFilterRow(filterState),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        Padding(
                          // Equal space above and below the search field.
                          padding: EdgeInsets.fromLTRB(
                            edgePadding,
                            AppSpacing.md,
                            edgePadding,
                            AppSpacing.md,
                          ),
                          child: _buildSearchField(filterState),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            edgePadding,
                            0,
                            edgePadding,
                            AppSpacing.sm,
                          ),
                          child: _buildFilterRow(filterState),
                        ),
                      ],
                      _buildListContent(
                        context,
                        visibleEmployees,
                        windowWidth,
                        edgePadding,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  /// Search field bound to the filter cubit (kept in sync with the query).
  Widget _buildSearchField(EmployeeFilterState filterState) {
    return EmployeeSearchBar(
      query: filterState.searchQuery,
      onChanged: (query) =>
          context.read<EmployeeFilterCubit>().setSearchQuery(query),
      controller: _searchController,
    );
  }

  /// One scrollable chips row with the sort menu pinned to its right end.
  Widget _buildFilterRow(EmployeeFilterState filterState) {
    return Row(
      children: [
        Expanded(
          child: EmployeeFilterChips(
            selected: filterState.filter,
            onSelected: (filter) =>
                context.read<EmployeeFilterCubit>().setFilter(filter),
          ),
        ),
        EmployeeSortMenu(
          selected: filterState.sortOption,
          onSelected: (option) =>
              context.read<EmployeeFilterCubit>().setSortOption(option),
        ),
      ],
    );
  }

  /// Grid (part of the page scroll) or the matching empty state.
  Widget _buildListContent(
    BuildContext context,
    List<Employee> visibleEmployees,
    double windowWidth,
    double edgePadding,
  ) {
    if (visibleEmployees.isEmpty) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          edgePadding,
          AppSpacing.lg,
          edgePadding,
          AppSpacing.md,
        ),
        child: buildEmptySearchState(
          onClearFilters: () {
            _searchController.clear();
            context.read<EmployeeFilterCubit>().resetFilters();
          },
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = EmployeeGridLayout.resolve(
          availableWidth: constraints.maxWidth,
          windowWidth: windowWidth,
          textScaler: MediaQuery.textScalerOf(context),
        );

        return GridView.builder(
          key: employeeGridKey,
          // The outer SingleChildScrollView owns scrolling so the whole page
          // moves together; the grid just lays out every card.
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            layout.horizontalPadding,
            0,
            layout.horizontalPadding,
            AppSpacing.md,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: layout.columns,
            crossAxisSpacing: EmployeeGridLayout.crossAxisSpacing,
            mainAxisSpacing: EmployeeGridLayout.mainAxisSpacing,
            childAspectRatio: layout.childAspectRatio,
          ),
          itemCount: visibleEmployees.length,
          itemBuilder: (context, index) {
            final employee = visibleEmployees[index];

            return EmployeeCard(
              employee: employee,
              onTap: () => showEmployeeDetails(context, employee),
            );
          },
        );
      },
    );
  }

  /// Runs one refresh and completes when the bloc reaches a terminal state.
  ///
  /// Refresh keeps the current content on screen, so the future returned to
  /// [RefreshIndicator] must resolve on the *next* state emission - with a
  /// timeout fallback because an identical payload (equal employee list plus
  /// a new syncedAt) is the only case where bloc still notifies, while a
  /// cancelled request could otherwise hang the spinner.
  Future<void> _handleRefresh(BuildContext context) {
    final bloc = context.read<EmployeeBloc>();

    bloc.add(const EmployeeRefreshRequested());

    return bloc.stream
        .firstWhere(
          (state) =>
              state is EmployeeLoaded ||
              state is EmployeeEmpty ||
              state is EmployeeError,
        )
        .timeout(refreshCompletionFallback, onTimeout: () => bloc.state);
  }
}

/// Caps and centres content on desktop widths (SPEC.md §8).
class _CenteredContent extends StatelessWidget {
  const _CenteredContent({required this.width, required this.child});

  /// Window width used for the breakpoint decision.
  final double width;

  /// Content to cap and centre.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!Breakpoints.shouldCapContentWidth(width)) {
      return child;
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: Breakpoints.maxContentWidth,
        ),
        child: child,
      ),
    );
  }
}
