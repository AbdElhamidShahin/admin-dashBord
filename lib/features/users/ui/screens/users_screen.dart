import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:admin_dashboard/core/services/injection_container.dart';
import 'package:admin_dashboard/core/theme/app_theme.dart';
import 'package:admin_dashboard/core/widgets/app_widgets.dart';
import 'package:admin_dashboard/features/users/data/models/app_user.dart';
import 'package:admin_dashboard/features/users/logic/cubit/users_cubit.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<UsersCubit>()..loadUsers(),
      child: const _UsersView(),
    );
  }
}

class _UsersView extends StatefulWidget {
  const _UsersView();

  @override
  State<_UsersView> createState() => _UsersViewState();
}

class _UsersViewState extends State<_UsersView> {
  String _searchQuery = '';
  String _roleFilter = '';
  int _currentPage = 0;
  int _rowsPerPage = 10;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<AppUser> _filtered(List<AppUser> all) {
    return all.where((u) {
      final q = _searchQuery.toLowerCase();
      final matchQ =
          q.isEmpty ||
          u.fullName.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q);
      final matchR = _roleFilter.isEmpty || u.role.toLowerCase() == _roleFilter;
      return matchQ && matchR;
    }).toList();
  }

  List<AppUser> _currentUsers(List<AppUser> users) {
    final start = _currentPage * _rowsPerPage;
    final end = (start + _rowsPerPage).clamp(0, users.length);
    if (start >= users.length) return [];
    return users.sublist(start, end);
  }

  void _showUserModal(BuildContext context, AppUser user) {
    showDialog(
      context: context,
      builder: (_) => _UserDetailModal(user: user),
    );
  }

  List<AppUser> _getUsers(UsersState state) {
    if (state is UsersLoaded) return state.users;
    if (state is UserActionLoading) return state.users;
    if (state is UserActionSuccess) return state.users;
    if (state is UserActionError) return state.users;
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UsersCubit, UsersState>(
      listener: (context, state) {
        if (state is UserActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.accent,
            ),
          );
        } else if (state is UserActionError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeader(
                title: 'المستخدمون',
                subtitle: 'إدارة المستخدمين المسجلين وصلاحياتهم',
              ),
              const SizedBox(height: 20),
              Expanded(
                child: BlocBuilder<UsersCubit, UsersState>(
                  builder: (context, state) {
                    if (state is UsersLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primary,
                        ),
                      );
                    }
                    if (state is UsersError) {
                      return EmptyState(
                        message: state.message,
                        icon: Icons.error_outline,
                        actionLabel: 'إعادة المحاولة',
                        onAction: () => context.read<UsersCubit>().loadUsers(),
                      );
                    }

                    final allUsers = _getUsers(state);
                    final filtered = _filtered(allUsers);
                    final admins = allUsers
                        .where((u) => u.role == 'admin')
                        .length;
                    final viewers = allUsers
                        .where((u) => u.role == 'viewer')
                        .length;

                    return LayoutBuilder(
                      builder: (ctx2, bc) {
                      final isMobile = bc.maxWidth < 600;
                      return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Stat cards — Wrap on mobile, Row on desktop
                        if (isMobile)
                          Column(
                            children: [
                              _UserStatCard(
                                label: 'إجمالي المستخدمين',
                                value: allUsers.length.toString(),
                                icon: Icons.people_rounded,
                                color: AppTheme.primary,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _UserStatCardRaw(
                                      label: 'المشرفون',
                                      value: admins.toString(),
                                      icon: Icons.admin_panel_settings_rounded,
                                      color: AppTheme.warning,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _UserStatCardRaw(
                                      label: 'المشاهدون',
                                      value: viewers.toString(),
                                      icon: Icons.visibility_rounded,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                        else
                          Row(
                          children: [
                            _UserStatCard(
                              label: 'إجمالي المستخدمين',
                              value: allUsers.length.toString(),
                              icon: Icons.people_rounded,
                              color: AppTheme.primary,
                            ),
                            const SizedBox(width: 16),
                            _UserStatCard(
                              label: 'المشرفون',
                              value: admins.toString(),
                              icon: Icons.admin_panel_settings_rounded,
                              color: AppTheme.warning,
                            ),
                            const SizedBox(width: 16),
                            _UserStatCard(
                              label: 'المشاهدون',
                              value: viewers.toString(),
                              icon: Icons.visibility_rounded,
                              color: AppTheme.primary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Table card
                        Expanded(
                          child: SectionContainer(
                            padding: EdgeInsets.zero,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Toolbar
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: LayoutBuilder(
                                    builder: (context, tbc) {
                                      final isMobileToolbar =
                                          tbc.maxWidth < 500;
                                      return Wrap(
                                    runSpacing: 8,
                                    spacing: 12,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: isMobileToolbar
                                            ? double.infinity
                                            : 220,
                                        child: TextField(
                                          controller: _searchCtrl,
                                          style: const TextStyle(
                                            color: AppTheme.textPrimary,
                                            fontSize: 13,
                                          ),
                                          decoration: InputDecoration(
                                            hintText: 'البحث بالاسم أو البريد…',
                                            prefixIcon: const Icon(
                                              Icons.search_rounded,
                                              color: AppTheme.textMuted,
                                              size: 18,
                                            ),
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  vertical: 10,
                                                ),
                                          ),
                                          onChanged: (v) => setState(() {
                                            _searchQuery = v;
                                            _currentPage = 0;
                                          }),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.surface,
                                          border: Border.all(
                                            color: AppTheme.cardBorder,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton<String>(
                                            value: _roleFilter,
                                            dropdownColor: AppTheme.surface,
                                            style: const TextStyle(
                                              color: AppTheme.textSecondary,
                                              fontSize: 13,
                                            ),
                                            hint: const Text(
                                              'كل الأدوار',
                                              style: TextStyle(
                                                color: AppTheme.textMuted,
                                                fontSize: 13,
                                              ),
                                            ),
                                            items: [
                                              DropdownMenuItem(
                                                value: '',
                                                child: Text(
                                                  'كل الأدوار',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                              DropdownMenuItem(
                                                value: 'admin',
                                                child: Text(
                                                  'مشرف',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                              DropdownMenuItem(
                                                value: 'viewer',
                                                child: Text(
                                                  'مشاهد',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ),
                                            ],
                                            onChanged: (v) => setState(() {
                                              _roleFilter = v ?? '';
                                              _currentPage = 0;
                                            }),
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        '${filtered.length} users',
                                        style: TextStyle(
                                          color: AppTheme.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.surface,
                                          border: Border.all(
                                            color: AppTheme.cardBorder,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton<int>(
                                            value: _rowsPerPage,
                                            dropdownColor: AppTheme.surface,
                                            style: const TextStyle(
                                              color: AppTheme.textSecondary,
                                              fontSize: 13,
                                            ),
                                            items: [10, 20, 50]
                                                .map(
                                                  (n) => DropdownMenuItem(
                                                    value: n,
                                                    child: Text(
                                                      '$n / page',
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  ),
                                                )
                                                .toList(),
                                            onChanged: (v) => setState(() {
                                              _rowsPerPage = v ?? 10;
                                              _currentPage = 0;
                                            }),
                                          ),
                                        ),
                                      ),
                                    ],
                                      );
                                    },
                                  ),
                                ),
                                const Divider(
                                  height: 1,
                                  color: AppTheme.cardBorder,
                                ),
                                // Table
                                Expanded(
                                  child: filtered.isEmpty
                                      ? const EmptyState(
                                          message: 'لا يوجد مستخدمون',
                                          icon: Icons.people_outline_rounded,
                                        )
                                      : Stack(
                                          children: [
                                            SingleChildScrollView(
                                              scrollDirection: Axis.horizontal,
                                              child: ConstrainedBox(
                                                constraints:
                                                    const BoxConstraints(
                                                        minWidth: 640),
                                                child: SingleChildScrollView(
                                                  child: _UsersTable(
                                                    users: _currentUsers(
                                                        filtered),
                                                    onView: (u) =>
                                                        _showUserModal(
                                                            context, u),
                                                    onDelete: (u) async {
                                                      final confirm =
                                                          await showDeleteConfirmDialog(
                                                        context,
                                                        u.fullName,
                                                      );
                                                      if (confirm == true &&
                                                          context.mounted) {
                                                        context
                                                            .read<UsersCubit>()
                                                            .deleteUser(u.id);
                                                      }
                                                    },
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if (state is UserActionLoading)
                                              const LoadingOverlay(),
                                          ],
                                        ),
                                ),
                                // Pagination
                                const Divider(
                                  height: 1,
                                  color: AppTheme.cardBorder,
                                ),
                                _PaginationBar(
                                  currentPage: _currentPage,
                                  totalItems: filtered.length,
                                  rowsPerPage: _rowsPerPage,
                                  onPageChanged: (p) =>
                                      setState(() => _currentPage = p),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                      }, // end LayoutBuilder builder
                    ); // end LayoutBuilder
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Users Table ─────────────────────────────────────────────────────────────

class _UsersTable extends StatelessWidget {
  final List<AppUser> users;
  final void Function(AppUser) onView;
  final void Function(AppUser) onDelete;

  const _UsersTable({
    required this.users,
    required this.onView,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Table(
      columnWidths: const {
        0: FixedColumnWidth(48),
        1: FlexColumnWidth(2),
        2: FlexColumnWidth(2.5),
        3: FlexColumnWidth(1.5),
        4: FlexColumnWidth(1.2),
        5: FixedColumnWidth(100),
      },
      children: [
        _header(),
        ...users.asMap().entries.map((e) => _row(context, e.key + 1, e.value)),
      ],
    );
  }

  TableRow _header() {
    return TableRow(
      decoration: const BoxDecoration(color: AppTheme.surface),
      children:
          [
                '#',
                'الاسم الكامل',
                'البريد الإلكتروني',
                'الرصيد',
                'الدور',
                'الإجراءات',
              ]
              .map(
                (l) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  child: Text(
                    l,
                    style: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
              )
              .toList(),
    );
  }

  TableRow _row(BuildContext context, int index, AppUser user) {
    return TableRow(
      decoration: BoxDecoration(
        border: const Border(top: BorderSide(color: AppTheme.divider)),
        color: Colors.transparent,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Text(
            '$index',
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Center(
                  child: Text(
                    user.fullName.isNotEmpty
                        ? user.fullName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  user.fullName,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Text(
            user.email,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Text(
            '\$${user.walletBalance.toStringAsFixed(2)}',
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: _RoleBadge(role: user.role),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              _ActionBtn(
                icon: Icons.visibility_outlined,
                color: AppTheme.primary,
                tooltip: 'عرض',
                onTap: () => onView(user),
              ),
              const SizedBox(width: 8),
              _ActionBtn(
                icon: Icons.delete_outline_rounded,
                color: AppTheme.error,
                tooltip: 'حذف',
                onTap: () => onDelete(user),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── User Detail Modal ────────────────────────────────────────────────────────

class _UserDetailModal extends StatelessWidget {
  final AppUser user;
  const _UserDetailModal({required this.user});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.cardBorder),
      ),
      child: Container(
        width: 460,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Center(
                    child: Text(
                      user.fullName.isNotEmpty
                          ? user.fullName[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      _RoleBadge(role: user.role),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: AppTheme.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(color: AppTheme.cardBorder),
            const SizedBox(height: 16),
            _DetailRow(label: 'البريد الإلكتروني', value: user.email),
            _DetailRow(
              label: 'الرصيد',
              value: '\$${user.walletBalance.toStringAsFixed(2)}',
            ),
            if (user.stripeCustomerId != null)
              _DetailRow(label: 'معرف Stripe', value: user.stripeCustomerId!),
            if (user.createdAt != null)
              _DetailRow(
                label: 'انضم في',
                value:
                    '${user.createdAt!.day}/${user.createdAt!.month}/${user.createdAt!.year}',
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                color: AppTheme.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: AppTheme.textPrimary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Shared Small Widgets ─────────────────────────────────────────────────────

class _RoleBadge extends StatelessWidget {
  final String role;
  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    final isAdmin = role.toLowerCase() == 'admin';
    final color = isAdmin ? AppTheme.warning : AppTheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        role.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;
  const _ActionBtn({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppTheme.cardBorder),
          ),
          child: Icon(icon, color: color, size: 15),
        ),
      ),
    );
  }
}

class _UserStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _UserStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: _UserStatCardRaw(
          label: label, value: value, icon: icon, color: color),
    );
  }
}

/// Raw card without the outer Expanded — used when caller provides its own Expanded.
class _UserStatCardRaw extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _UserStatCardRaw({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaginationBar extends StatelessWidget {
  final int currentPage;
  final int totalItems;
  final int rowsPerPage;
  final void Function(int) onPageChanged;

  const _PaginationBar({
    required this.currentPage,
    required this.totalItems,
    required this.rowsPerPage,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final totalPages = totalItems == 0
        ? 1
        : (totalItems / rowsPerPage).ceil().clamp(1, 9999);
    final start = totalItems == 0 ? 0 : currentPage * rowsPerPage + 1;
    final end = totalItems == 0
        ? 0
        : ((currentPage + 1) * rowsPerPage).clamp(0, totalItems);

    // Sliding window: show at most 5 page buttons
    final pageStart = (currentPage - 2).clamp(
      0,
      (totalPages - 5).clamp(0, totalPages),
    );
    final pageCount = (totalPages - pageStart).clamp(0, 5);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text(
            totalItems > 0 ? '$start–$end of $totalItems' : 'لا نتائج',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
          const Spacer(),
          Row(
            children: [
              _PageBtn(
                label: '‹',
                enabled: currentPage > 0,
                onTap: () => onPageChanged(currentPage - 1),
              ),
              ...List.generate(pageCount, (i) {
                final pageIndex = pageStart + i;
                return _PageBtn(
                  label: '${pageIndex + 1}',
                  isActive: pageIndex == currentPage,
                  onTap: () => onPageChanged(pageIndex),
                );
              }),
              _PageBtn(
                label: '›',
                enabled: currentPage < totalPages - 1,
                onTap: () => onPageChanged(currentPage + 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PageBtn extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool enabled;
  final VoidCallback onTap;

  const _PageBtn({
    required this.label,
    this.isActive = false,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isActive ? AppTheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isActive ? AppTheme.primary : AppTheme.cardBorder,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isActive
                    ? Colors.white
                    : enabled
                    ? AppTheme.textSecondary
                    : AppTheme.textMuted,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
