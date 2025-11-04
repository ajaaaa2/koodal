import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/presentation/pages/activities/create_event_page.dart';
import 'package:flutter_application_1/presentation/pages/activities/event_detail_page.dart';
import 'package:flutter_application_1/core/widgets/empty_state.dart';
import 'package:flutter_application_1/presentation/bloc/event/event_event.dart';
import 'package:flutter_application_1/core/utils/constants.dart';

import '../../bloc/event/event_bloc.dart';
import '../../bloc/event/event_state.dart';

class ModernActivitiesPage extends StatefulWidget {
  const ModernActivitiesPage({Key? key}) : super(key: key);

  @override
  State<ModernActivitiesPage> createState() => _ModernActivitiesPageState();
}

class _ModernActivitiesPageState extends State<ModernActivitiesPage> {
  String selectedCategory = 'All';
  final List<String> categories = [
    'All',
    'Tech',
    'Gaming',
    'Outdoor',
    'Music',
    'Art',
    'AI',
  ];

  @override
  void initState() {
    super.initState();
    context.read<EventBloc>().add(const LoadEventsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Modern App Bar
          SliverAppBar(
            floating: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            elevation: 0,
            title: const Text(
              'Events & Activities',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(AppConstants.smallPadding),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: AppConstants.purpleGradient,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, size: 20),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      fullscreenDialog: true,
                      builder: (context) => const CreateEventPage(),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.calendar_today_outlined),
                onPressed: () {},
              ),
            ],
          ),

          // Search Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.defaultPadding,
                vertical: AppConstants.smallPadding,
              ),
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search events, locations...',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                    prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
                    suffixIcon: Icon(
                      Icons.filter_list,
                      color: Colors.grey.shade600,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Category Filters
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.defaultPadding,
                  vertical: AppConstants.smallPadding,
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = category == selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(
                      right: AppConstants.smallPadding,
                    ),
                    child: GestureDetector(
                      onTap: () {
                        setState(() => selectedCategory = category);
                        context.read<EventBloc>().add(
                          LoadEventsEvent(category: category),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? const LinearGradient(
                                  colors: AppConstants.purpleGradient,
                                )
                              : null,
                          color: isSelected ? null : const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Text(
                            category,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.grey.shade400,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Upcoming Events Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.defaultPadding,
                AppConstants.defaultPadding,
                AppConstants.defaultPadding,
                12,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '🎉 Upcoming Events',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text('View Calendar'),
                  ),
                ],
              ),
            ),
          ),

          // Featured Event Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.defaultPadding,
              ),
              child: _FeaturedEventCard(),
            ),
          ),

          // Events Bloc Builder
          BlocBuilder<EventBloc, EventState>(
            builder: (context, state) {
              if (state is EventLoading) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (state is EventsLoaded) {
                if (state.events.isEmpty) {
                  return const SliverFillRemaining(
                    child: EmptyState(
                      icon: Icons.event_busy_outlined,
                      title: 'No Events Found',
                      message:
                          'There are no events in this category right now.',
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final event = state.events[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EventDetailPage(
                                eventId: event.id,
                                eventTitle: event.title,
                              ),
                            ),
                          );
                        },
                        child: _ModernEventCard(
                          event: event,
                          onJoin: () {
                            context.read<EventBloc>().add(
                              JoinEventEvent(event.id.toString()),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Joining "${event.title}"...'),
                                backgroundColor: AppConstants.tealGradient[0],
                              ),
                            );
                          },
                        ),
                      );
                    }, childCount: state.events.length),
                  ),
                );
              }

              if (state is EventError) {
                return SliverFillRemaining(
                  hasScrollBody: true,
                  child: SingleChildScrollView(
                    child: EmptyState(
                      icon: Icons.error_outline,
                      title: 'Something Went Wrong',
                      message: state.message,
                      actionLabel: 'Try Again',
                      onAction: () {
                        context.read<EventBloc>().add(
                          LoadEventsEvent(category: selectedCategory),
                        );
                      },
                    ),
                  ),
                );
              }

              return const SliverFillRemaining(
                child: Center(child: Text('An unknown error occurred.')),
              );
            },
          ),
        ],
      ),
    );
  }
}

// --- Helper Widgets ---

class _FeaturedEventCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppConstants.purpleGradient[0].withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.network(
              'https://picsum.photos/seed/featured/800/400',
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
              ),
            ),
          ),
          Positioned(
            top: AppConstants.defaultPadding,
            left: AppConstants.defaultPadding,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppConstants.pinkGradient[1],
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, size: 14, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    'Featured',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: AppConstants.defaultPadding,
            left: AppConstants.defaultPadding,
            right: AppConstants.defaultPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Tech Summit 2025',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: AppConstants.smallPadding),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 14, color: Colors.white70),
                    SizedBox(width: 6),
                    Text(
                      'Dec 15, 2023 • 9:00 PM',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    SizedBox(width: AppConstants.defaultPadding),
                    Icon(Icons.people, size: 14, color: Colors.white70),
                    SizedBox(width: 6),
                    Text(
                      '120+ attending',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModernEventCard extends StatefulWidget {
  final dynamic event;
  final VoidCallback onJoin;

  const _ModernEventCard({required this.event, required this.onJoin, Key? key})
    : super(key: key);

  @override
  State<_ModernEventCard> createState() => _ModernEventCardState();
}

class _ModernEventCardState extends State<_ModernEventCard> {
  bool isInterested = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Event Image
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: Image.network(
                  'https://picsum.photos/seed/${widget.event.id}/800/400',
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 180,
                    color: Colors.grey.shade800,
                    child: const Center(
                      child: Icon(Icons.image_not_supported_outlined),
                    ),
                  ),
                ),
              ),
              // Category Tag
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(
                      AppConstants.buttonRadius,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppConstants.tealGradient[0],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.event.categories != null &&
                                widget.event.categories.isNotEmpty
                            ? widget.event.categories[0]
                            : 'Event',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Favorite Button
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  onTap: () => setState(() => isInterested = !isInterested),
                  child: Container(
                    padding: const EdgeInsets.all(AppConstants.smallPadding),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isInterested ? Icons.favorite : Icons.favorite_border,
                      color: isInterested
                          ? AppConstants.pinkGradient[1]
                          : Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Event Details
          Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date and Share
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: AppConstants.purpleGradient,
                        ),
                        borderRadius: BorderRadius.circular(
                          AppConstants.smallPadding,
                        ),
                      ),
                      child: Text(
                        _formatDate(widget.event.dateTime),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.share_outlined,
                      size: 20,
                      color: Colors.grey.shade600,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Title
                Text(
                  widget.event.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),

                // Location
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF121212),
                        borderRadius: BorderRadius.circular(
                          AppConstants.smallPadding,
                        ),
                      ),
                      child: Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: AppConstants.tealGradient[0],
                      ),
                    ),
                    const SizedBox(width: AppConstants.smallPadding),
                    Expanded(
                      child: Text(
                        widget.event.location,
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.smallPadding),

                // Organizer
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF121212),
                        borderRadius: BorderRadius.circular(
                          AppConstants.smallPadding,
                        ),
                      ),
                      child: Icon(
                        Icons.person_outline,
                        size: 16,
                        color: AppConstants.tealGradient[0],
                      ),
                    ),
                    const SizedBox(width: AppConstants.smallPadding),
                    Text(
                      'by ${widget.event.organizer}',
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.defaultPadding),

                // Attendees & Join Button
                Row(
                  children: [
                    // Attendee Avatars
                    SizedBox(
                      width: 80,
                      height: 30,
                      child: Stack(
                        children: List.generate(3, (index) {
                          if (widget.event.attendeesCount > index) {
                            return Positioned(
                              left: index * 20.0,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF1E1E1E),
                                    width: 2,
                                  ),
                                ),
                                child: CircleAvatar(
                                  radius: 15,
                                  backgroundImage: NetworkImage(
                                    'https://picsum.photos/seed/${widget.event.id}$index/100/100',
                                  ),
                                ),
                              ),
                            );
                          } else {
                            return const SizedBox.shrink();
                          }
                        }),
                      ),
                    ),
                    const SizedBox(width: AppConstants.smallPadding),

                    // Attendee Count
                    Text(
                      '+${widget.event.attendeesCount} going',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade400,
                      ),
                    ),
                    const Spacer(),

                    // Join Button
                    Container(
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: AppConstants.purpleGradient,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: AppConstants.purpleGradient[0].withOpacity(
                              0.3,
                            ),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: widget.onJoin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Join',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? dateTime) {
    if (dateTime == null) return 'Date TBD';
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
}
