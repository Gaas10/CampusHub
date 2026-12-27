import 'package:flutter/material.dart';

import '../../models/event_model.dart';
import '../../repositories/event_repository.dart';
import '../../widgets/card_list.dart';
import '../../widgets/event_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/tab_page.dart';
import 'event_form_screen.dart';

/// The admin's Events tab: all events, the next one first.
class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  late Stream<List<EventModel>> _events;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() => _events = EventRepository().watchEvents();

  void _retry() => setState(_listen);

  void _openForm([EventModel? event]) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => EventFormScreen(event: event)));
  }

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: 'Events',
      addTooltip: 'Add event',
      onAdd: () => _openForm(),
      child: StreamBuilder<List<EventModel>>(
        stream: _events,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error, onRetry: _retry);
          }
          if (!snapshot.hasData) return const LoadingView();
          if (snapshot.data!.isEmpty) {
            return const EmptyView(
              icon: Icons.event_outlined,
              title: 'No events yet',
              message: 'Tap + to add one, for example a workshop.',
            );
          }

          // The stream starts with the oldest event. Show the coming events
          // first and the finished ones after them, latest first.
          final now = DateTime.now();
          final coming = snapshot.data!.where((e) => e.endAt.isAfter(now));
          final finished = snapshot.data!.where((e) => !e.endAt.isAfter(now));
          final events = [...coming, ...finished.toList().reversed];

          return CardList(
            itemCount: events.length,
            itemBuilder: (context, index) => EventCard(
              event: events[index],
              onTap: () => _openForm(events[index]),
            ),
          );
        },
      ),
    );
  }
}
