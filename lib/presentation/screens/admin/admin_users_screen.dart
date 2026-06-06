import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/network/dio_client.dart';
import '../../widgets/common/common_widgets.dart';

final adminUsersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final res = await DioClient.instance.get('/admin/users');
  return List<Map<String, dynamic>>.from(res.data);
});

class AdminUsersScreen extends ConsumerWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(adminUsersProvider);

    return Scaffold(
      appBar: const GradientAppBar(title: 'User Management'),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(adminUsersProvider),
        child: usersAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) =>
              AppErrorWidget(message: e.toString(), onRetry: () => ref.invalidate(adminUsersProvider)),
          data: (users) => users.isEmpty
              ? const EmptyStateWidget(icon: Icons.people_outline, title: 'No users found')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: users.length,
                  itemBuilder: (ctx, i) => _UserTile(
                    user: users[i],
                    onToggle: () async {
                      await DioClient.instance.put(
                          '/admin/users/${users[i]['id']}/toggle-status');
                      ref.invalidate(adminUsersProvider);
                    },
                  ),
                ),
        ),
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onToggle;

  const _UserTile({required this.user, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final isActive = user['is_active'] as bool? ?? true;
    final role = user['role'] as String? ?? 'CUSTOMER';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: Text(
              AppHelpers.initials(user['name'] ?? 'U'),
              style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user['name'] ?? '',
                    style: const TextStyle(
                        fontFamily: 'Outfit', fontWeight: FontWeight.w700)),
                Text(user['email'] ?? '',
                    style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 12,
                        color: AppColors.textSecondary)),
                StatusChip(
                  label: role,
                  color: role == 'SHOP_OWNER'
                      ? AppColors.secondary
                      : role == 'ADMIN'
                          ? AppColors.primary
                          : AppColors.info,
                ),
              ],
            ),
          ),
          Switch(
            value: isActive,
            activeColor: AppColors.success,
            onChanged: (_) => onToggle(),
          ),
        ],
      ),
    );
  }
}
