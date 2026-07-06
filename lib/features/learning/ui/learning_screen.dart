import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/animal.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/shimmer_box.dart';
import '../../library/data/animal_repository.dart';
import '../bloc/learning_bloc.dart';

class LearningScreen extends StatelessWidget {
  final String animalId;
  const LearningScreen({super.key, required this.animalId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LearningBloc(AnimalRepository(sl<AppDatabase>()))
        ..add(LearningLoaded(animalId)),
      child: const _LearningView(),
    );
  }
}

class _LearningView extends StatelessWidget {
  const _LearningView();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: BlocBuilder<LearningBloc, LearningState>(
        builder: (context, state) {
          if (state is LearningInitial || state is LearningLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2));
          }
          if (state is LearningNotFound) {
            return Center(child: Text('Animal not found.', style: AppTextStyles.bodySmall));
          }
          if (state is LearningError) {
            return Center(child: Text(state.message, style: AppTextStyles.bodySmall));
          }
          if (state is LearningReady) {
            return _AnimalDetail(animal: state.animal);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _AnimalDetail extends StatelessWidget {
  final Animal animal;
  const _AnimalDetail({required this.animal});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          backgroundColor: AppColors.background,
          leading: GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              margin: const EdgeInsets.all(8),
              decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
              child: const Icon(Icons.arrow_back, color: AppColors.primary, size: 20),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: animal.imageUrl != null
                ? ColorFiltered(
                    colorFilter: const ColorFilter.matrix([
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0, 0, 0, 1, 0,
                    ]),
                    child: CachedNetworkImage(
                      imageUrl: animal.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const ShimmerBox(),
                      errorWidget: (context, url, err) => const ColoredBox(color: AppColors.background),
                    ),
                  )
                : const ColoredBox(color: AppColors.background),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 48),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(animal.category.toUpperCase(), style: AppTextStyles.label),
              const SizedBox(height: 10),
              Text(animal.name, style: AppTextStyles.display.copyWith(fontSize: 40)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (animal.scientificName != null)
                    _InfoTag(icon: '🔬', label: 'Also known as', value: animal.scientificName!),
                  if (animal.conservationStatus != null)
                    _InfoTag(icon: '🛡️', label: 'Status', value: animal.conservationStatus!),
                  _InfoTag(
                    icon: '🌿',
                    label: 'Type',
                    value: animal.category[0].toUpperCase() + animal.category.substring(1),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text('About this animal', style: AppTextStyles.label.copyWith(letterSpacing: 1.5)),
              const SizedBox(height: 12),
              Text(animal.longDescription, style: AppTextStyles.body.copyWith(fontSize: 16, height: 1.7)),
              if (animal.imageAttribution.artist != null) ...[
                const SizedBox(height: 20),
                Text(
                  'Photo: ${animal.imageAttribution.artist} · ${animal.imageAttribution.licenseShortName ?? ''}',
                  style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                ),
              ],
              const SizedBox(height: 40),
              AppButton(
                label: 'Take Quiz',
                onTap: () => context.push('/quiz/${animal.id}'),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _InfoTag extends StatelessWidget {
  final String icon;
  final String label;
  final String value;

  const _InfoTag({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(), style: AppTextStyles.statLabel),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontStyle: label == 'Also known as' ? FontStyle.italic : FontStyle.normal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
