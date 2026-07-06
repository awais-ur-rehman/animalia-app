import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/quiz.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../bloc/quiz_bloc.dart';
import '../data/quiz_repository.dart';

class QuizScreen extends StatelessWidget {
  final String animalId;
  const QuizScreen({super.key, required this.animalId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => QuizBloc(QuizRepository(sl<AppDatabase>()), animalId)
        ..add(const QuizLoaded()),
      child: const _QuizView(),
    );
  }
}

class _QuizView extends StatelessWidget {
  const _QuizView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuizBloc, QuizState>(
      builder: (context, state) {
        if (state is QuizInitial || state is QuizLoading) {
          return const AppScaffold(
            body: Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2)),
          );
        }
        if (state is QuizNoQuiz) {
          return AppScaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('No quiz available yet.', style: AppTextStyles.bodySmall),
                  const SizedBox(height: 24),
                  AppButton(label: 'Go Back', onTap: () => context.pop()),
                ],
              ),
            ),
          );
        }
        if (state is QuizFinished) {
          return _ResultView(state: state);
        }
        if (state is QuizInProgress) {
          return _InProgressView(state: state);
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _InProgressView extends StatelessWidget {
  final QuizInProgress state;
  const _InProgressView({required this.state});

  @override
  Widget build(BuildContext context) {
    final q = state.currentQuestion;
    final isTrueFalse = q is TrueFalseQuestion;
    final answered = state.selectedIndex != null;

    return AppScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Icon(Icons.close, color: AppColors.primary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: LinearProgressIndicator(
                        value: (state.currentIndex + 1) / state.questions.length,
                        backgroundColor: AppColors.divider,
                        color: AppColors.primary,
                        minHeight: 4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${state.currentIndex + 1}/${state.questions.length}',
                    style: AppTextStyles.label,
                  ),
                ],
              ),
              const SizedBox(height: 40),
              Text(q.prompt, style: AppTextStyles.heading),
              const SizedBox(height: 40),
              if (isTrueFalse) ...[
                _Option(
                  label: 'True',
                  selected: state.selectedIndex == 0,
                  correct: state.selectedIndex == 0 ? state.selectedCorrect : null,
                  onTap: answered
                      ? null
                      : () => context.read<QuizBloc>().add(
                            AnswerSelected(index: 0, correct: q.answer == true),
                          ),
                ),
                const SizedBox(height: 12),
                _Option(
                  label: 'False',
                  selected: state.selectedIndex == 1,
                  correct: state.selectedIndex == 1 ? state.selectedCorrect : null,
                  onTap: answered
                      ? null
                      : () => context.read<QuizBloc>().add(
                            AnswerSelected(index: 1, correct: q.answer == false),
                          ),
                ),
              ] else ...[
                for (int i = 0; i < (q as MultipleChoiceQuestion).options.length; i++) ...[
                  _Option(
                    label: q.options[i],
                    selected: state.selectedIndex == i,
                    correct: state.selectedIndex == i ? state.selectedCorrect : null,
                    onTap: answered
                        ? null
                        : () => context.read<QuizBloc>().add(
                              AnswerSelected(index: i, correct: i == q.answerIndex),
                            ),
                  ),
                  if (i < q.options.length - 1) const SizedBox(height: 12),
                ],
              ],
              const Spacer(),
              if (answered)
                AppButton(
                  label: state.isLast ? 'See Results' : 'Next',
                  onTap: () => context.read<QuizBloc>().add(const NextPressed()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  final String label;
  final bool selected;
  final bool? correct;
  final VoidCallback? onTap;

  const _Option({required this.label, required this.selected, this.correct, this.onTap});

  @override
  Widget build(BuildContext context) {
    Color bg = AppColors.surface;
    Color border = AppColors.divider;

    if (selected && correct == true) { bg = AppColors.primary; border = AppColors.primary; }
    if (selected && correct == false) { bg = AppColors.divider; border = AppColors.secondary; }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: 1.5),
        ),
        child: Text(
          label,
          style: AppTextStyles.body.copyWith(
            color: selected && correct == true ? AppColors.white : AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  final QuizFinished state;
  const _ResultView({required this.state});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(state.passed ? 'Great job!' : 'Keep trying!', style: AppTextStyles.display),
              const SizedBox(height: 16),
              Text('${state.score}%', style: AppTextStyles.stat.copyWith(fontSize: 64)),
              const SizedBox(height: 8),
              Text('${state.correct} out of ${state.total} correct', style: AppTextStyles.bodySmall),
              const SizedBox(height: 16),
              Text(
                state.passed
                    ? 'You passed! The next animal is now unlocked.'
                    : 'You need 70% to unlock the next animal. Give it another go!',
                style: AppTextStyles.body,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              AppButton(
                label: state.passed ? 'Keep Exploring' : 'Try Again',
                onTap: () => state.passed ? context.go('/library') : context.pop(),
              ),
              if (state.passed) ...[
                const SizedBox(height: 16),
                AppButton.secondary(
                  label: 'Back to Library',
                  onTap: () => context.go('/library'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
