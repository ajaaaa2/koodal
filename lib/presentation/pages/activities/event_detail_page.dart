// lib/presentation/pages/activities/event_detail_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/widgets/loading_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:flutter_application_1/data/models/event_model.dart';
import 'package:flutter_application_1/presentation/bloc/event/event_bloc.dart';
import 'package:flutter_application_1/presentation/bloc/event/event_event.dart';
import 'package:flutter_application_1/presentation/bloc/event/event_state.dart';
import 'package:flutter_application_1/core/widgets/gradient_button.dart';
import 'package:flutter_application_1/core/utils/constants.dart';

class EventDetailPage extends StatefulWidget {
  final String eventId;
  final String eventTitle; // Pass title for the app bar while loading

  const EventDetailPage({
    Key? key,
    required this.eventId,
    required this.eventTitle,
  }) : super(key: key);

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  @override
  void initState() {
    super.initState();
    // Fetch the full event details
    context.read<EventBloc>().add(LoadEventDetailsEvent(widget.eventId));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // We wrap the entire Scaffold in the BlocBuilder so that 'state'
    // is available to both the body and the bottomNavigationBar.
    return BlocBuilder<EventBloc, EventState>(
      builder: (context, state) {
        return Scaffold(
          // The body's content now comes from a helper method
          body: _buildBodyContent(context, theme, state),

          // The bottomNavigationBar can now correctly access the 'state' variable
          bottomNavigationBar: (state is EventDetailsLoaded)
              ? _buildBottomBar(context, theme, state.event)
              : null,
        );
      },
    );
  }

  // This contains the logic that was previously in the Scaffold's body
  Widget _buildBodyContent(
    BuildContext context,
    ThemeData theme,
    EventState state,
  ) {
    if (state is EventDetailsLoaded) {
      // --- UI for when event is loaded ---
      return _buildEventDetails(context, theme, state.event);
    }

    if (state is EventError) {
      // --- UI for error ---
      return Center(child: Text('Error: ${state.message}'));
    }

    // --- UI for loading ---
    // Show a simple app bar with the title while loading
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.eventTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: const LoadingWidget(message: 'Loading event details...'),
    );
  }

  // --- Main widget with all event details ---
  Widget _buildEventDetails(
    BuildContext context,
    ThemeData theme,
    EventModel event,
  ) {
    return CustomScrollView(
      slivers: [
        // --- Collapsing App Bar with Image ---
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(AppConstants.smallPadding),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back, size: 20),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(AppConstants.smallPadding),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.share_outlined, size: 20),
              ),
              onPressed: () {},
            ),
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(AppConstants.smallPadding),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.favorite_border, size: 20),
              ),
              onPressed: () {},
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  // Use mock image based on ID
                  'https://picsum.photos/seed/${event.id}/800/600',
                  fit: BoxFit.cover,
                ),
                // Gradient overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.6, 1.0],
                      colors: [
                        Colors.transparent,
                        theme.scaffoldBackgroundColor,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // --- Event Content ---
        SliverList(
          delegate: SliverChildListDelegate([
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.largePadding,
                0,
                AppConstants.largePadding,
                AppConstants.largePadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: AppConstants.largePadding),

                  // Date & Time
                  _InfoCard(
                    icon: Icons.calendar_today_outlined,
                    // --- FIX: Use list index [0] ---
                    iconColor: AppConstants.purpleGradient[0],
                    title: DateFormat('EEEE, MMMM d').format(event.dateTime),
                    subtitle: DateFormat('h:mm a').format(event.dateTime),
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),

                  // Location
                  _InfoCard(
                    icon: Icons.location_on_outlined,
                    // --- FIX: Use list index [0] ---
                    iconColor: AppConstants.tealGradient[0],
                    title: event.location,
                    subtitle: 'View on map', // Mock subtitle
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),

                  // Organizer
                  _InfoCard(
                    icon: Icons.person_outline,
                    // --- FIX: Use list index [0] ---
                    iconColor: AppConstants.pinkGradient[0],
                    title: event.organizer,
                    subtitle: 'Organizer',
                  ),
                  const SizedBox(height: 32),

                  // About this event
                  const Text(
                    'About this event',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),
                  Text(
                    event.description,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade400,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Attendees
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Attendees',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${event.attendeesCount} going',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),
                  _buildAttendeeList(event),
                  const SizedBox(height: 100), // Padding for bottom bar
                ],
              ),
            ),
          ]),
        ),
      ],
    );
  }

  // --- Persistent Bottom Bar ---
  Widget _buildBottomBar(
    BuildContext context,
    ThemeData theme,
    EventModel event,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.largePadding,
        vertical: AppConstants.defaultPadding,
      ).copyWith(bottom: 32),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        border: Border(top: BorderSide(color: Colors.grey.shade800, width: 1)),
      ),
      child: GradientButton(
        onPressed: () {
          context.read<EventBloc>().add(JoinEventEvent(event.id));
          ScaffoldMessenger.of(context).showSnackBar(
            // --- FIX: Removed const ---
            SnackBar(
              content: Text('Joining "${event.title}"...'),
              // --- FIX: Use list index [0] ---
              backgroundColor: AppConstants.tealGradient[0],
            ),
          );
        },
        gradientColors: AppConstants.purpleGradient,
        child: const Text('Join Event'),
      ),
    );
  }

  // --- Helper for attendee list ---
  Widget _buildAttendeeList(EventModel event) {
    return SizedBox(
      height: 50,
      child: Stack(
        children: List.generate(
          event.attendeesCount > 5 ? 5 : event.attendeesCount,
          (index) {
            // Show up to 5 avatars
            if (index == 4 && event.attendeesCount > 5) {
              // --- "More" Circle ---
              return Positioned(
                left: index * 40.0,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade700, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      '+${event.attendeesCount - 4}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              );
            }
            // --- Attendee Avatar ---
            return Positioned(
              left: index * 40.0,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    width: 2,
                  ),
                ),
                child: CircleAvatar(
                  radius: 25,
                  backgroundImage: NetworkImage(
                    'https://picsum.photos/seed/${event.id}$index/100/100',
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// --- Helper for info cards (Date, Location, etc.) ---
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _InfoCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          ),
          child: Icon(icon, color: iconColor, size: 28),
        ),
        const SizedBox(width: AppConstants.defaultPadding),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
              ),
            ],
          ),
        ),
      ],
    );
  }
}