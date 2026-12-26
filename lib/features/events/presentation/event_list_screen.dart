import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../application/event_providers.dart';
import '../data/event_repository_impl.dart';
import '../domain/event_model.dart';
import 'widgets/event_form_drawer.dart';

enum _EventFilter { upcoming, past }

class EventListScreen extends ConsumerStatefulWidget {
  const EventListScreen({super.key});

  @override
  ConsumerState<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends ConsumerState<EventListScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  EventModel? _selectedEvent;
  _EventFilter _filter = _EventFilter.upcoming;
  String _searchQuery = '';
  bool _isDeleting = false;

  void _openEventForm([EventModel? event]) {
    setState(() => _selectedEvent = event);
    _scaffoldKey.currentState?.openEndDrawer();
  }

  void _closeDrawer() {
    if (_scaffoldKey.currentState?.isEndDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _deleteEvent(EventModel event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Event'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      await ref.read(eventRepositoryProvider).deleteEvent(event);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Event deleted.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is StateError
                ? error.message.toString()
                : 'Unable to delete event: $error',
          ),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(eventsStreamProvider);
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: Drawer(
        width: width < 600 ? width * 0.94 : 600,
        backgroundColor: AppColors.background,
        child: EventFormDrawer(
          key: ValueKey(_selectedEvent?.id ?? 'create-event'),
          event: _selectedEvent,
          onClose: _closeDrawer,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Manage Events',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 24),
                ),
                ElevatedButton.icon(
                  onPressed: () => _openEventForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('Create Event'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Card(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final compact = constraints.maxWidth < 620;
                          final searchField = TextField(
                            decoration: InputDecoration(
                              hintText: 'Search event, location, or notes...',
                              prefixIcon: const Icon(
                                Icons.search,
                                color: AppColors.textSecondary,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 0,
                                horizontal: 16,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            onChanged: (value) => setState(
                              () => _searchQuery = value.trim().toLowerCase(),
                            ),
                          );
                          final filter = DropdownButtonFormField<_EventFilter>(
                            isExpanded: true,
                            initialValue: _filter,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 0,
                                horizontal: 16,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: _EventFilter.upcoming,
                                child: Text('Upcoming events'),
                              ),
                              DropdownMenuItem(
                                value: _EventFilter.past,
                                child: Text('Past events'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _filter = value);
                              }
                            },
                          );

                          if (compact) {
                            return Column(
                              children: [
                                searchField,
                                const SizedBox(height: 12),
                                filter,
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(flex: 3, child: searchField),
                              const SizedBox(width: 16),
                              Expanded(flex: 2, child: filter),
                            ],
                          );
                        },
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final minWidth = constraints.maxWidth < 700
                              ? 700.0
                              : constraints.maxWidth;
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: minWidth,
                              height: constraints.maxHeight,
                              child: Column(
                                children: [
                                  Container(
                                    color: AppColors.background,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      children: [
                                        _buildHeaderCell('Date', flex: 2),
                                        _buildHeaderCell(
                                          'Event Title',
                                          flex: 4,
                                        ),
                                        _buildHeaderCell('Location', flex: 3),
                                        _buildHeaderCell('Time', flex: 2),
                                        _buildHeaderCell('Price', flex: 2),
                                        _buildHeaderCell('Notes', flex: 3),
                                        const SizedBox(width: 96),
                                      ],
                                    ),
                                  ),
                                  const Divider(
                                    height: 1,
                                    color: AppColors.border,
                                  ),
                                  Expanded(
                                    child: eventsAsync.when(
                                      loading: () => const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                      error: (error, stackTrace) {
                                        final isPermissionDenied =
                                            error is FirebaseException &&
                                            error.code == 'permission-denied';
                                        return Center(
                                          child: Text(
                                            isPermissionDenied
                                                ? 'Events access is denied. Sign in with an active admin account.'
                                                : 'Unable to load events: $error',
                                            style: const TextStyle(
                                              color: AppColors.danger,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        );
                                      },
                                      data: (events) =>
                                          _buildEventRows(events, _filter),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventRows(List<EventModel> events, _EventFilter filter) {
    final now = DateTime.now();
    final filteredEvents = events.where((event) {
      final isUpcoming = !event.eventDateTime.isBefore(now);
      final matchesFilter = filter == _EventFilter.upcoming
          ? isUpcoming
          : !isUpcoming;
      final query = _searchQuery;
      final matchesSearch =
          query.isEmpty ||
          event.title.toLowerCase().contains(query) ||
          event.location.toLowerCase().contains(query) ||
          event.notes.toLowerCase().contains(query);
      return matchesFilter && matchesSearch;
    }).toList();

    filteredEvents.sort((a, b) {
      final comparison = a.eventDateTime.compareTo(b.eventDateTime);
      return filter == _EventFilter.upcoming ? comparison : -comparison;
    });

    if (filteredEvents.isEmpty) {
      return Center(
        child: Text(
          _searchQuery.isEmpty ? 'No events found.' : 'No matching events.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.separated(
      itemCount: filteredEvents.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: AppColors.border),
      itemBuilder: (context, index) {
        final event = filteredEvents[index];
        return InkWell(
          onTap: () => _openEventForm(event),
          hoverColor: AppColors.background,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    DateFormat('MMM d, yyyy').format(event.eventDateTime),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Row(
                    children: [
                      _EventThumbnail(event: event),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          event.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    event.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    DateFormat.jm().format(event.eventDateTime),
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    event.price == null
                        ? 'Free'
                        : '\$${event.price!.toStringAsFixed(2)}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    event.notes.isEmpty ? '-' : event.notes,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                SizedBox(
                  width: 96,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: 'Edit event',
                        icon: const Icon(
                          Icons.edit,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                        onPressed: () => _openEventForm(event),
                      ),
                      IconButton(
                        tooltip: 'Delete event',
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: AppColors.danger,
                        ),
                        onPressed: _isDeleting
                            ? null
                            : () => _deleteEvent(event),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderCell(String text, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _EventThumbnail extends StatelessWidget {
  final EventModel event;

  const _EventThumbnail({required this.event});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      clipBehavior: Clip.antiAlias,
      child: event.imageUrl == null || event.imageUrl!.isEmpty
          ? const Icon(Icons.event_outlined, color: AppColors.primary, size: 22)
          : Image.network(
              event.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.event_outlined,
                color: AppColors.primary,
                size: 22,
              ),
            ),
    );
  }
}
