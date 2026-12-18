import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../screens/run_screen.dart';
import '../screens/training_detail_screen.dart';
import '../services/training_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import '../utils/error_text.dart';
import 'common.dart';

// Widgety pro zobrazení tréninku sdílené kalendářem a detailem tréninku.

IconData trainingTypeIcon(TrainingType type) => switch (type) {
  TrainingType.run => Icons.directions_run,
  TrainingType.strength => Icons.fitness_center,
  TrainingType.technique => Icons.sports_soccer,
  TrainingType.recovery => Icons.self_improvement,
  TrainingType.other => Icons.event,
  TrainingType.match => Icons.emoji_events,
};

/// Barva akce: společný trénink indigo, individuální zelenomodrá, zápas
/// oranžová (viz AppColors). Používá ji ikona, štítek i tečka v týdenním
/// kalendáři.
Color trainingColor(Training training) {
  if (training.isMatch) return AppColors.match;
  return training.isTeam ? AppColors.team : AppColors.individual;
}

/// Otevře detail akce (tréninku nebo zápasu).
void openTrainingDetail(
  BuildContext context, {
  required String teamId,
  required Training training,
  required bool isCoach,
}) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => TrainingDetailScreen(
        teamId: teamId,
        trainingId: training.id,
        isCoach: isCoach,
      ),
    ),
  );
}

/// Štítek druhu akce – „Společný“, „Individuální“, nebo „Zápas“.
String trainingKindLabel(Training training) {
  if (training.isMatch) return 'Zápas';
  return training.isTeam ? 'Společný' : 'Individuální';
}

/// Ikona s barevným popiskem – stav tréninku nebo počet odpovědí.
class TrainingStatusLabel extends StatelessWidget {
  const TrainingStatusLabel({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// Štítek „Společný“ / „Individuální“ / „Zápas“.
class TrainingKindChip extends StatelessWidget {
  const TrainingKindChip({super.key, required this.training});

  final Training training;

  @override
  Widget build(BuildContext context) {
    final color = trainingColor(training);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        trainingKindLabel(training),
        style: TextStyle(
          color: AppColors.readable(context, color),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Stav individuálního tréninku jednoho hráče.
TrainingStatusLabel individualStatusLabel(IndividualStatus status) =>
    switch (status) {
      IndividualStatus.planned => const TrainingStatusLabel(
        icon: Icons.schedule,
        color: AppColors.planned,
        label: 'Naplánovaný',
      ),
      IndividualStatus.done => const TrainingStatusLabel(
        icon: Icons.check_circle,
        color: AppColors.success,
        label: 'Splněný',
      ),
      IndividualStatus.missed => const TrainingStatusLabel(
        icon: Icons.cancel,
        color: AppColors.danger,
        label: 'Nesplněný',
      ),
    };

/// Odpověď hráče na společný trénink.
TrainingStatusLabel teamResponseLabel(TrainingResponse? response) =>
    switch (response) {
      TrainingResponse.yes => const TrainingStatusLabel(
        icon: Icons.check_circle,
        color: AppColors.success,
        label: 'Budu',
      ),
      TrainingResponse.no => const TrainingStatusLabel(
        icon: Icons.cancel,
        color: AppColors.danger,
        label: 'Nebudu',
      ),
      _ => const TrainingStatusLabel(
        icon: Icons.help_outline,
        color: AppColors.neutral,
        label: 'Bez odpovědi',
      ),
    };

/// Karta tréninku v kalendáři. Hráč na ní rovnou odpovídá / plní trénink,
/// trenér vidí souhrn odpovědí. [players] (uid -> jméno hráčů týmu) je
/// potřeba jen pro trenérský souhrn.
///
/// [compact] je užší verze pro časovou osu kalendáře – čas je vedle karty,
/// takže se v kartě neopakuje, a štítek druhu akce je pod názvem.
///
/// [caption] je malý řádek nad názvem – na obrazovce Oznámení den a tým
/// akce („Zítra · středa 11. 11. · SFC Opava“).
class TrainingCard extends StatelessWidget {
  const TrainingCard({
    super.key,
    required this.teamId,
    required this.training,
    required this.isCoach,
    this.players = const {},
    this.onTap,
    this.compact = false,
    this.caption,
  });

  final String teamId;
  final Training training;
  final bool isCoach;
  final Map<String, String> players;
  final VoidCallback? onTap;
  final bool compact;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final caption = this.caption;
    final details = [
      if (!compact) formatTimeRange(training.startAt, training.endAt),
      ?training.place,
    ].join(' · ');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (caption != null) ...[
                Text(
                  caption,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  IconBadge(
                    icon: trainingTypeIcon(training.type),
                    size: compact ? 38 : 44,
                    color: trainingColor(training),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          training.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        if (details.isNotEmpty)
                          Text(
                            details,
                            style: TextStyle(color: colors.onSurfaceVariant),
                          ),
                        if (compact) ...[
                          const SizedBox(height: 6),
                          TrainingKindChip(training: training),
                        ],
                      ],
                    ),
                  ),
                  if (!compact) TrainingKindChip(training: training),
                ],
              ),
              const SizedBox(height: 14),
              if (isCoach)
                TrainingCoachSummary(training: training, players: players)
              else
                TrainingPlayerActions(teamId: teamId, training: training),
            ],
          ),
        ),
      ),
    );
  }
}

/// Trenérský souhrn: počty BUDU / NEBUDU / bez odpovědi u společného
/// tréninku, počet splnění u individuálního.
class TrainingCoachSummary extends StatelessWidget {
  const TrainingCoachSummary({
    super.key,
    required this.training,
    required this.players,
  });

  final Training training;
  final Map<String, String> players;

  @override
  Widget build(BuildContext context) {
    if (training.isTeam) {
      final yes = players.keys
          .where((uid) => training.responses[uid] == TrainingResponse.yes)
          .length;
      final no = players.keys
          .where((uid) => training.responses[uid] == TrainingResponse.no)
          .length;
      return Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          TrainingStatusLabel(
            icon: Icons.check_circle,
            color: AppColors.success,
            label: 'Přijde $yes',
          ),
          TrainingStatusLabel(
            icon: Icons.cancel,
            color: AppColors.danger,
            label: 'Nepřijde $no',
          ),
          TrainingStatusLabel(
            icon: Icons.help_outline,
            color: AppColors.neutral,
            label: 'Bez odpovědi ${players.length - yes - no}',
          ),
        ],
      );
    }

    // Hráči, kteří mezitím z týmu odešli, se nepočítají.
    final assigned = training.assignedTo.where(players.containsKey).toList();
    final done = assigned
        .where((uid) => training.statusOf(uid) == IndividualStatus.done)
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pro: ${assigned.map((uid) => players[uid]).join(', ')}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        TrainingStatusLabel(
          icon: Icons.check_circle,
          color: AppColors.success,
          label: 'Splněno $done / ${assigned.length}',
        ),
      ],
    );
  }
}

/// Akce hráče: BUDU / NEBUDU u společného tréninku, u individuálního jeho
/// stav a tlačítka pro splnění (u běhu navíc „Začít běh“).
class TrainingPlayerActions extends StatelessWidget {
  const TrainingPlayerActions({
    super.key,
    required this.teamId,
    required this.training,
  });

  final String teamId;
  final Training training;

  Future<void> _respond(
    BuildContext context,
    TrainingResponse? response,
  ) async {
    try {
      await TrainingService().respond(teamId, training.id, response);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorText(e))));
    }
  }

  /// Zrušení splnění smaže i záznam běhu (viz TrainingService.respond) –
  /// u běhu se proto nejdřív zeptá, ať hráč trasu nesmaže omylem.
  Future<void> _undoDone(BuildContext context) async {
    if (training.type == TrainingType.run) {
      final confirmed = await confirmDialog(
        context,
        title: 'Zrušit splnění?',
        message: 'Smaže se i zaznamenaný běh, pokud nějaký máš.',
        confirmLabel: 'Zrušit splnění',
      );
      if (!confirmed || !context.mounted) return;
    }
    await _respond(context, null);
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return training.isTeam
        ? _buildTeam(context, training.responses[uid])
        : _buildIndividual(context, training.statusOf(uid));
  }

  Widget _buildTeam(BuildContext context, TrainingResponse? response) {
    if (!training.canRespond) return teamResponseLabel(response);

    return Row(
      children: [
        Expanded(
          child: _ChoiceButton(
            label: 'BUDU',
            icon: Icons.check,
            color: AppColors.success,
            selected: response == TrainingResponse.yes,
            onPressed: () => _respond(context, TrainingResponse.yes),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ChoiceButton(
            label: 'NEBUDU',
            icon: Icons.close,
            color: AppColors.danger,
            selected: response == TrainingResponse.no,
            onPressed: () => _respond(context, TrainingResponse.no),
          ),
        ),
      ],
    );
  }

  Widget _buildIndividual(BuildContext context, IndividualStatus status) {
    final label = individualStatusLabel(status);
    switch (status) {
      case IndividualStatus.missed:
        return label;
      case IndividualStatus.done:
        return Row(
          children: [
            label,
            const Spacer(),
            TextButton(
              onPressed: () => _undoDone(context),
              child: const Text('Zrušit splnění'),
            ),
          ],
        );
      case IndividualStatus.planned:
        if (training.type != TrainingType.run) {
          return SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Označit jako splněný'),
              onPressed: () => _respond(context, TrainingResponse.done),
            ),
          );
        }
        // Běh jde splnit i ručně – např. když hráč běžel bez telefonu.
        return Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: const Text('Začít běh'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        RunScreen(teamId: teamId, training: training),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.check),
                label: const Text('Splněno'),
                onPressed: () => _respond(context, TrainingResponse.done),
              ),
            ),
          ],
        );
    }
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (selected) {
      return FilledButton.icon(
        // Bílý text – v tmavém režimu by výchozí barva textu na zelené
        // a červené nebyla čitelná.
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
        ),
        icon: Icon(icon),
        label: Text(label),
        onPressed: onPressed,
      );
    }
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withValues(alpha: 0.5), width: 1.5),
      ),
      icon: Icon(icon),
      label: Text(label),
      onPressed: onPressed,
    );
  }
}
