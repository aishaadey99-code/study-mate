import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/services/study_streak_service.dart';
import '../../../core/utils/planner_error_message.dart';
import '../../../models/study_streak.dart';

class StudyStreakCard extends StatefulWidget {
  const StudyStreakCard({required this.service, super.key});

  final StudyStreakService service;

  @override
  State<StudyStreakCard> createState() => _StudyStreakCardState();
}

class _StudyStreakCardState extends State<StudyStreakCard> {
  late final Stream<StudyStreak> _streakStream;
  bool _isCheckingIn = false;
  String? _checkInError;

  @override
  void initState() {
    super.initState();
    _streakStream = widget.service.watchStreak();
  }

  Future<void> _checkIn() async {
    setState(() {
      _isCheckingIn = true;
      _checkInError = null;
    });

    try {
      final result = await widget.service.checkInToday();
      if (mounted) {
        final message = switch (result) {
          StudyCheckInResult.checkedIn =>
            'Today is added to your study streak.',
          StudyCheckInResult.alreadyCheckedIn =>
            'Today has already been counted in your streak.',
        };
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        setState(() => _checkInError = PlannerErrorMessage.from(error));
      }
    } on FormatException catch (error) {
      if (mounted) {
        setState(() => _checkInError = PlannerErrorMessage.from(error));
      }
    } finally {
      if (mounted) {
        setState(() => _isCheckingIn = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<StudyStreak>(
      stream: _streakStream,
      builder: (context, snapshot) {
        final today = DateTime.now();
        final streak = snapshot.data;
        final checkedIn = streak?.hasCheckedInOn(today) ?? false;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.large),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final content = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.butterYellow,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.local_fire_department_rounded,
                            color: AppColors.darkText,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.medium),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Study streak',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              Text(
                                'Small, steady study days add up.',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.large),
                    if (snapshot.hasError)
                      Text(
                        PlannerErrorMessage.from(snapshot.error!),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      )
                    else if (snapshot.connectionState ==
                            ConnectionState.waiting &&
                        !snapshot.hasData)
                      const LinearProgressIndicator()
                    else if (streak != null)
                      Wrap(
                        spacing: AppSpacing.doubleExtraLarge,
                        runSpacing: AppSpacing.medium,
                        children: [
                          _StreakCount(
                            label: 'Current streak',
                            value: streak.currentStreakOn(today),
                            icon: Icons.local_fire_department_outlined,
                          ),
                          _StreakCount(
                            label: 'Longest streak',
                            value: streak.longestStreak,
                            icon: Icons.emoji_events_outlined,
                          ),
                        ],
                      ),
                    if (_checkInError != null) ...[
                      const SizedBox(height: AppSpacing.medium),
                      Text(
                        _checkInError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.large),
                    FilledButton.icon(
                      onPressed:
                          snapshot.hasError ||
                              snapshot.connectionState ==
                                  ConnectionState.waiting ||
                              checkedIn ||
                              _isCheckingIn
                          ? null
                          : _checkIn,
                      icon: _isCheckingIn
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              checkedIn
                                  ? Icons.check_rounded
                                  : Icons.edit_calendar_outlined,
                            ),
                      label: Text(
                        checkedIn ? 'Studied today' : 'Mark today as studied',
                      ),
                    ),
                  ],
                );

                if (constraints.maxWidth < 560) {
                  return content;
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: content),
                    if (checkedIn)
                      const Padding(
                        padding: EdgeInsets.only(left: AppSpacing.large),
                        child: Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primarySage,
                          size: 36,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _StreakCount extends StatelessWidget {
  const _StreakCount({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.primarySage),
        const SizedBox(width: AppSpacing.small),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$value ${value == 1 ? 'day' : 'days'}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ],
    );
  }
}
