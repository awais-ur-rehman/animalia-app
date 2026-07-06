import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/animal.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../library/data/animal_repository.dart';
import '../bloc/profile_bloc.dart';
import '../data/profile_repository.dart';

const _validAvatars = {
  'avatar_bee', 'avatar_penguin', 'avatar_frog', 'avatar_axolotl', 'avatar_jellyfish',
};

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileBloc(ProfileRepository(
        sl<ApiClient>(),
        sl<AppDatabase>(),
        sl<SecureStorage>(),
        AnimalRepository(sl<AppDatabase>()),
      ))..add(const ProfileLoaded()),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileSignedOut || state is ProfileDeleted) {
          context.go('/auth/login');
        }
        if (state is ProfileError) {
          AppToast.show(context, state.message, type: ToastType.error);
        }
      },
      child: SafeArea(
        bottom: false,
        child: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            if (state is ProfileInitial || state is ProfileLoading) {
              return const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2));
            }
            if (state is ProfileReady) {
              return _ProfileContent(state: state);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final ProfileReady state;
  const _ProfileContent({required this.state});

  @override
  Widget build(BuildContext context) {
    final stats = state.stats;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profile', style: AppTextStyles.display),
          const SizedBox(height: 28),
          if (stats.name != null) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (stats.avatarKey != null && _validAvatars.contains(stats.avatarKey))
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.asset(
                      'assets/icons/${stats.avatarKey}.png',
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0E0E0),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      stats.name![0].toUpperCase(),
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                  ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(stats.name!, style: AppTextStyles.heading),
                    if (stats.ageBand != null)
                      Text('Age group: ${stats.ageBand}', style: AppTextStyles.bodySmall),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 28),
          ],
          Row(
            children: [
              Expanded(child: _StatBox(value: '${stats.unlocked} / ${stats.total}', label: 'ANIMALS\nUNLOCKED')),
              const SizedBox(width: 12),
              Expanded(child: _StatBox(value: '${stats.avgScore}%', label: 'AVERAGE\nSCORE')),
            ],
          ),
          const SizedBox(height: 56),
          const Divider(color: AppColors.divider),
          const SizedBox(height: 28),
          Text('Photo Credits', style: AppTextStyles.title),
          const SizedBox(height: 8),
          Text(
            'Animal images are licensed from Wikimedia Commons under Creative Commons licenses.',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => _showCredits(context, stats.credits),
            child: Text(
              'View all credits',
              style: AppTextStyles.bodySmall.copyWith(
                decoration: TextDecoration.underline,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 40),
          AppButton.secondary(
            label: 'Sign Out',
            onTap: () => context.read<ProfileBloc>().add(const LogoutRequested()),
          ),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: state.deleting ? null : () => _confirmDelete(context),
              child: state.deleting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(color: Colors.red, strokeWidth: 2),
                    )
                  : const Text('Delete Account', style: TextStyle(color: Colors.red)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final bloc = context.read<ProfileBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete account?'),
        content: const Text(
          'This permanently deletes your account, your child profile, and all quiz progress. This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) bloc.add(const DeleteAccountRequested());
  }

  void _showCredits(BuildContext ctx, List<Animal> animals) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        expand: false,
        builder: (_, ctrl) => ListView.separated(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          itemCount: animals.length,
          separatorBuilder: (_, i) => const Divider(color: AppColors.divider),
          itemBuilder: (_, i) {
            final a = animals[i];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.name, style: AppTextStyles.label),
                  if (a.imageAttribution.artist != null)
                    Text(
                      '${a.imageAttribution.artist} · ${a.imageAttribution.licenseShortName ?? ''}',
                      style: AppTextStyles.bodySmall,
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;

  const _StatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: AppTextStyles.stat),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.statLabel),
        ],
      ),
    );
  }
}
