import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/animal_card.dart';
import '../../library/data/animal_repository.dart';
import '../bloc/quiz_tab_bloc.dart';
import '../data/quiz_repository.dart';

class QuizTabScreen extends StatelessWidget {
  const QuizTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => QuizTabBloc(
        AnimalRepository(sl<AppDatabase>()),
        QuizRepository(sl<AppDatabase>()),
      )..add(const QuizTabLoaded()),
      child: const _QuizTabView(),
    );
  }
}

class _QuizTabView extends StatelessWidget {
  const _QuizTabView();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: Text('Review', style: AppTextStyles.display),
          ),
          Expanded(
            child: BlocBuilder<QuizTabBloc, QuizTabState>(
              builder: (context, state) {
                if (state is QuizTabInitial || state is QuizTabLoading) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2));
                }
                if (state is QuizTabError) {
                  return Center(child: Text(state.message, style: AppTextStyles.bodySmall));
                }
                if (state is QuizTabReady) {
                  if (state.entries.isEmpty) {
                    return Center(
                      child: Text(
                        'Complete your first quiz to see it here.',
                        style: AppTextStyles.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 120),
                    itemCount: state.entries.length,
                    separatorBuilder: (_, i) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final entry = state.entries[i];
                      return Stack(
                        children: [
                          AnimalCard(
                            animal: entry.animal,
                            locked: false,
                            onTap: () {
                              final bloc = context.read<QuizTabBloc>();
                              context
                                  .push('/quiz/${entry.animal.id}')
                                  .then((_) => bloc.add(const QuizTabLoaded()));
                            },
                          ),
                          if (entry.bestScore != null)
                            Positioned(
                              top: 16,
                              right: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: Text(
                                  '${entry.bestScore}%',
                                  style: AppTextStyles.label.copyWith(color: AppColors.white),
                                ),
                              ),
                            ),
                        ],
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
