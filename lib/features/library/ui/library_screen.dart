import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/animal_card.dart';
import '../bloc/library_bloc.dart';
import '../data/animal_repository.dart';

const _categories = ['All', 'mammal', 'bird', 'reptile', 'amphibian', 'fish', 'insect', 'invertebrate'];

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LibraryBloc(AnimalRepository(sl<AppDatabase>()))..add(LibraryLoaded()),
      child: const _LibraryView(),
    );
  }
}

class _LibraryView extends StatelessWidget {
  const _LibraryView();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: Text('Discover', style: AppTextStyles.display),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 36,
            child: BlocBuilder<LibraryBloc, LibraryState>(
              builder: (context, state) {
                final selected = state is LibraryReady ? state.category : null;
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: _categories.length,
                  separatorBuilder: (_, i) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final cat = _categories[i];
                    final isAll = cat == 'All';
                    final active = isAll ? selected == null : selected == cat;
                    return GestureDetector(
                      onTap: () => context
                          .read<LibraryBloc>()
                          .add(LibraryCategoryFiltered(isAll ? null : cat)),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: active ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          cat[0].toUpperCase() + cat.substring(1),
                          style: AppTextStyles.label.copyWith(
                            color: active ? AppColors.white : AppColors.secondary,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: BlocBuilder<LibraryBloc, LibraryState>(
              builder: (context, state) {
                if (state is LibraryLoading || state is LibraryInitial) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2));
                }
                if (state is LibraryError) {
                  return Center(child: Text(state.message, style: AppTextStyles.bodySmall, textAlign: TextAlign.center));
                }
                if (state is LibraryReady) {
                  if (state.animals.isEmpty) {
                    return Center(child: Text('No animals in this category yet.', style: AppTextStyles.bodySmall));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 120),
                    itemCount: state.animals.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final animal = state.animals[i];
                      final locked = !state.unlockedIds.contains(animal.id);
                      return AnimalCard(
                        animal: animal,
                        locked: locked,
                        onTap: () => context.push('/animal/${animal.id}'),
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
