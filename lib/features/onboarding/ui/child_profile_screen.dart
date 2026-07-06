import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_toast.dart';
import '../bloc/child_profile_bloc.dart';
import '../data/child_repository.dart';

const _avatars = ['avatar_bee', 'avatar_penguin', 'avatar_frog', 'avatar_axolotl', 'avatar_jellyfish'];
const _bands = ['4-6', '7-9', '10-12'];
const _bandLabels = ['Ages 4–6', 'Ages 7–9', 'Ages 10–12'];

class ChildProfileScreen extends StatelessWidget {
  const ChildProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChildProfileBloc(ChildRepository(sl<ApiClient>(), sl<AppDatabase>())),
      child: const _ChildProfileView(),
    );
  }
}

class _ChildProfileView extends StatefulWidget {
  const _ChildProfileView();

  @override
  State<_ChildProfileView> createState() => _ChildProfileViewState();
}

class _ChildProfileViewState extends State<_ChildProfileView> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChildProfileBloc, ChildProfileState>(
      listenWhen: (p, c) => p.error != c.error || p.savedSynced != c.savedSynced,
      listener: (context, state) {
        if (state.error != null) {
          AppToast.show(context, state.error!, type: ToastType.error);
        }
        if (state.savedSynced != null) {
          if (state.savedSynced == false) {
            AppToast.show(context, 'Saved locally. Will sync when online.');
          }
          context.go('/library');
        }
      },
      child: AppScaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(32, 48, 32, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Child's\nProfile", style: AppTextStyles.display),
                const SizedBox(height: 8),
                Text(
                  'Set up once. Your child picks their own adventure from here.',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 40),
                AppTextField(
                  label: "Child's Name",
                  controller: _name,
                  textInputAction: TextInputAction.done,
                  onChanged: (v) => context.read<ChildProfileBloc>().add(NameChanged(v)),
                ),
                const SizedBox(height: 32),
                Text('Pick an Avatar', style: AppTextStyles.label),
                const SizedBox(height: 16),
                BlocBuilder<ChildProfileBloc, ChildProfileState>(
                  buildWhen: (p, c) => p.avatar != c.avatar,
                  builder: (context, state) => _AvatarGrid(
                    selected: state.avatar,
                    onSelect: (key) => context.read<ChildProfileBloc>().add(AvatarChanged(key)),
                  ),
                ),
                const SizedBox(height: 32),
                Text('Age Group', style: AppTextStyles.label),
                const SizedBox(height: 12),
                BlocBuilder<ChildProfileBloc, ChildProfileState>(
                  buildWhen: (p, c) => p.band != c.band,
                  builder: (context, state) => _BandPicker(
                    selected: state.band,
                    onSelect: (b) => context.read<ChildProfileBloc>().add(AgeBandChanged(b)),
                  ),
                ),
                const SizedBox(height: 48),
                BlocBuilder<ChildProfileBloc, ChildProfileState>(
                  buildWhen: (p, c) => p.saving != c.saving,
                  builder: (context, state) => AppButton(
                    label: 'Start Exploring',
                    loading: state.saving,
                    onTap: () => context.read<ChildProfileBloc>().add(const SaveRequested()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AvatarGrid extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;

  const _AvatarGrid({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = (constraints.maxWidth - 24) / 3;
        Widget tile(String key) {
          final isSelected = key == selected;
          return GestureDetector(
            onTap: () => onSelect(key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary.withValues(alpha: 0.08) : AppColors.surface,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.divider,
                  width: 2,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/icons/$key.png',
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        }
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [tile(_avatars[0]), tile(_avatars[1]), tile(_avatars[2])],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                tile(_avatars[3]),
                SizedBox(width: size * 0.13),
                tile(_avatars[4]),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _BandPicker extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;

  const _BandPicker({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_bands.length, (i) {
        final isSelected = _bands[i] == selected;
        return Expanded(
          child: GestureDetector(
            onTap: () => onSelect(_bands[i]),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(right: i < _bands.length - 1 ? 8 : 0),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.divider,
                  width: 1.5,
                ),
              ),
              child: Text(
                _bandLabels[i],
                textAlign: TextAlign.center,
                style: AppTextStyles.label.copyWith(
                  color: isSelected ? AppColors.white : AppColors.secondary,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
