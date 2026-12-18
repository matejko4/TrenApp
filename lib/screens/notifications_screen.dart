import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/team_service.dart';
import '../services/training_service.dart';
import '../utils/date_format.dart';
import '../utils/error_text.dart';
import '../widgets/account_actions.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/common.dart';
import '../widgets/empty_state.dart';
import '../widgets/training_widgets.dart';

/// Rozdělení akcí ze všech týmů na obrazovce Oznámení:
///  - [unanswered] – společné akce, na které hráč ještě neodpověděl
///    BUDU / NEBUDU (všechny nadcházející, nejbližší první),
///  - [soon] – ostatní akce dnes a zítra, které ještě neskončily.
///
/// Stejné akce hlídají připomínky v telefonu (ReminderService) – po
/// notifikaci tu hráč najde, na co má odpovědět.
({List<TeamTraining> unanswered, List<TeamTraining> soon}) splitNotifications(
  List<TeamTraining> items, {
  required String uid,
  required DateTime now,
}) {
  final dayAfterTomorrow = DateTime(now.year, now.month, now.day + 2);
  final unanswered = <TeamTraining>[];
  final soon = <TeamTraining>[];
  for (final item in items) {
    final training = item.training;
    final start = training.startAt;
    final notStarted = start.isAfter(now);

    // Společná akce končí koncem (nebo začátkem, když konec není zadaný),
    // individuální trénink jde splnit až do konce dne (viz Training.isOver).
    final bool notOver;
    if (training.isTeam) {
      notOver = notStarted || (training.endAt?.isAfter(now) ?? false);
    } else {
      notOver = DateTime(start.year, start.month, start.day + 1).isAfter(now);
    }
    if (!notOver) continue;

    if (!item.isCoach &&
        training.isTeam &&
        notStarted &&
        training.responses[uid] == null) {
      unanswered.add(item);
    } else if (start.isBefore(dayAfterTomorrow)) {
      soon.add(item);
    }
  }
  return (unanswered: unanswered, soon: soon);
}

/// Oznámení – co po uživateli aplikace chce a co ho čeká:
///  - „Čeká na tvou odpověď“ – akce bez odpovědi BUDU / NEBUDU,
///  - „Dnes a zítra“ – nejbližší akce ze všech týmů.
///
/// Karty jsou stejné jako v kalendáři (odpovídá se rovnou na nich),
/// navíc je u nich den a název týmu.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final Stream<List<TeamTraining>> _upcoming = TrainingService()
      .streamMyUpcoming();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Oznámení'),
        actions: const [LogoutButton()],
      ),
      body: StreamBuilder<List<TeamTraining>>(
        stream: _upcoming,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(errorText(snapshot.error!)));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final (:unanswered, :soon) = splitNotifications(
            snapshot.data!,
            uid: FirebaseAuth.instance.currentUser?.uid ?? '',
            now: DateTime.now(),
          );
          if (unanswered.isEmpty && soon.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications,
              title: 'Žádná oznámení',
              message:
                  'Tady uvidíš akce, na které ještě nemáš odpověď, '
                  'a co tě čeká dnes a zítra.',
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              if (unanswered.isNotEmpty) ...[
                const SectionTitle('Čeká na tvou odpověď'),
                for (final item in unanswered) _EventCard(item: item),
                const SizedBox(height: 8),
              ],
              if (soon.isNotEmpty) ...[
                const SectionTitle('Dnes a zítra'),
                for (final item in soon) _EventCard(item: item),
              ],
            ],
          );
        },
      ),
      bottomNavigationBar: const AppBottomBar(current: AppTab.notifications),
    );
  }
}

/// Karta akce s dnem a týmem. Trenér na ní vidí souhrn odpovědí, a proto
/// si načte soupisku týmu (kolik hráčů ještě neodpovědělo).
class _EventCard extends StatefulWidget {
  _EventCard({required this.item})
    // Klíč podle akce – když se seznam změní, karta si nenechá soupisku
    // jiného týmu.
    : super(key: ValueKey('${item.teamId}/${item.training.id}'));

  final TeamTraining item;

  @override
  State<_EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<_EventCard> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>>? _members =
      widget.item.isCoach
      ? TeamService().streamTeamMembers(widget.item.teamId)
      : null;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _members,
      builder: (context, snapshot) {
        final members = snapshot.data?.docs;
        return TrainingCard(
          teamId: item.teamId,
          training: item.training,
          isCoach: item.isCoach,
          players: members == null ? const {} : playerNames(members),
          caption:
              '${formatDayHeader(item.training.startAt)} · ${item.teamName}',
          onTap: () => openTrainingDetail(
            context,
            teamId: item.teamId,
            training: item.training,
            isCoach: item.isCoach,
          ),
        );
      },
    );
  }
}
