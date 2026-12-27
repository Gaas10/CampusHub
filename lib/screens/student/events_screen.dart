import 'package:flutter/material.dart';

import '../../models/class_model.dart';
import '../../models/event_model.dart';
import '../../models/user_model.dart';
import '../../repositories/event_repository.dart';
import '../../widgets/card_list.dart';
import '../../widgets/event_card.dart';
import '../../widgets/my_class_builder.dart';
import '../../widgets/state_views.dart';
import '../../widgets/tab_page.dart';
import 'event_details_screen.dart';

/// The student's Events tab: coming events for everyone, their faculty or
/// their class.
class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: 'Events',
      child: MyClassBuilder(
        uid: user.id,
        builder: (context, myClass) => _EventList(myClass: myClass),
      ),
    );
  }
}

class _EventList extends StatefulWidget {
  const _EventList({required this.myClass});

  final ClassModel myClass;

  @override
  State<_EventList> createState() => _EventListState();
}

class _EventListState extends State<_EventList> {
  late Stream<List<EventModel>> _events;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() => _events = EventRepository().watchUpcomingEvents();

  void _retry() => setState(_listen);

  void _openDetails(EventModel event) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => EventDetailsScreen(event: event)));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<EventModel>>(
      stream: _events,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return ErrorView(error: snapshot.error, onRetry: _retry);
        }
        if (!snapshot.hasData) return const LoadingView();

        // Filtered here in Dart: "everyone OR my faculty OR my class" uses
        // three different fields, too much for one simple query.
        final events = snapshot.data!
            .where(
              (event) => event.isFor(
                classId: widget.myClass.id,
                facultyId: widget.myClass.facultyId,
              ),
            )
            .toList();
        if (events.isEmpty) {
          return const EmptyView(
            icon: Icons.event_outlined,
            title: 'No coming events',
            message: 'Events for you, your class or your faculty appear here.',
          );
        }
        return CardList(
          itemCount: events.length,
          itemBuilder: (context, index) => EventCard(
            event: events[index],
            onTap: () => _openDetails(events[index]),
          ),
        );
      },
    );
  }
}
