import 'package:flutter/material.dart';

import '../../models/announcement_model.dart';
import '../../repositories/announcement_repository.dart';
import '../../widgets/announcement_card.dart';
import '../../widgets/card_list.dart';
import '../../widgets/state_views.dart';
import '../../widgets/tab_page.dart';
import 'announcement_form_screen.dart';

/// The admin's News tab: important announcements first, then the newest.
class AnnouncementListScreen extends StatefulWidget {
  const AnnouncementListScreen({super.key});

  @override
  State<AnnouncementListScreen> createState() => _AnnouncementListScreenState();
}

class _AnnouncementListScreenState extends State<AnnouncementListScreen> {
  late Stream<List<AnnouncementModel>> _announcements;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() =>
      _announcements = AnnouncementRepository().watchAnnouncements();

  void _retry() => setState(_listen);

  void _openForm([AnnouncementModel? announcement]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AnnouncementFormScreen(announcement: announcement),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: 'News',
      addTooltip: 'Add announcement',
      onAdd: () => _openForm(),
      child: StreamBuilder<List<AnnouncementModel>>(
        stream: _announcements,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error, onRetry: _retry);
          }
          if (!snapshot.hasData) return const LoadingView();

          final announcements = snapshot.data!;
          if (announcements.isEmpty) {
            return const EmptyView(
              icon: Icons.campaign_outlined,
              title: 'No announcements yet',
              message: 'Tap + to publish the first one.',
            );
          }
          return CardList(
            itemCount: announcements.length,
            itemBuilder: (context, index) => AnnouncementCard(
              announcement: announcements[index],
              onTap: () => _openForm(announcements[index]),
            ),
          );
        },
      ),
    );
  }
}
