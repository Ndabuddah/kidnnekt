import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/event_service.dart';
import '../widgets/event_modification_widget.dart';
import '../theme/widget_theme_helper.dart';
import '../widgets/student_picker.dart';
import '../widgets/event_attendance_widget.dart';

class EventManagementScreen extends StatefulWidget {
  final String schoolId;
  final String userId;

  const EventManagementScreen({
    super.key,
    required this.schoolId,
    required this.userId,
  });

  @override
  State<EventManagementScreen> createState() => _EventManagementScreenState();
}

class _EventManagementScreenState extends State<EventManagementScreen>
    with SingleTickerProviderStateMixin {
  final EventService _eventService = EventService();
  late TabController _tabController;
  
  List<EventModel> _allEvents = [];
  List<EventModel> _filteredEvents = [];
  bool _isLoading = true;
  String _searchQuery = '';
  EventType? _selectedTypeFilter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadEvents();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadEvents() async {
    setState(() => _isLoading = true);
    try {
      final events = await _eventService.getSchoolEvents(schoolId: widget.schoolId);
      setState(() {
        _allEvents = events;
        _filteredEvents = events;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading events: $e')),
        );
      }
    }
  }

  void _filterEvents() {
    setState(() {
      _filteredEvents = _allEvents.where((event) {
        final matchesSearch = event.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                            event.description.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesType = _selectedTypeFilter == null || event.type == _selectedTypeFilter;
        return matchesSearch && matchesType;
      }).toList();
    });
  }

  Future<void> _createNewEvent() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EventCreationScreen(
          schoolId: widget.schoolId,
          createdBy: widget.userId,
        ),
      ),
    );
    
    if (result == true) {
      _loadEvents();
    }
  }

  Future<void> _modifyEvent(EventModel event) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EventModificationWidget(
          event: event,
          onEventModified: () => _loadEvents(),
        ),
      ),
    );
    
    if (result == true) {
      _loadEvents();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Management'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'All Events', icon: Icon(Icons.event)),
            Tab(text: 'Attendance', icon: Icon(Icons.people)),
            Tab(text: 'Analytics', icon: Icon(Icons.analytics)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildEventsTab(),
          _buildAttendanceTab(),
          _buildAnalyticsTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createNewEvent,
        backgroundColor: Colors.blue.shade600,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEventsTab() {
    return Column(
      children: [
        // Search and filter bar
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey.shade50,
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search events...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (value) {
                  _searchQuery = value;
                  _filterEvents();
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<EventType?>(
                      value: _selectedTypeFilter,
                      decoration: InputDecoration(
                        labelText: 'Filter by Type',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      items: [
                        const DropdownMenuItem<EventType?>(
                          value: null,
                          child: Text('All Types'),
                        ),
                        ...EventType.values.map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(_getEventTypeLabel(type)),
                        )),
                      ],
                      onChanged: (value) {
                        _selectedTypeFilter = value;
                        _filterEvents();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _searchQuery = '';
                        _selectedTypeFilter = null;
                        _filteredEvents = _allEvents;
                      });
                    },
                    icon: const Icon(Icons.clear),
                    label: const Text('Clear'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade600,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Events list
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _filteredEvents.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.event_busy,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No events found',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Create your first event or adjust your filters',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadEvents,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredEvents.length,
                        itemBuilder: (context, index) {
                          final event = _filteredEvents[index];
                          return _buildEventCard(event);
                        },
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildEventCard(EventModel event) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getEventTypeLabel(event.type),
                        style: TextStyle(
                          color: _getEventTypeColor(event.type),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!event.isActive)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'CANCELLED',
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              event.description,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  '${event.startDate.day}/${event.startDate.month}/${event.startDate.year}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                const SizedBox(width: 16),
                Icon(Icons.access_time, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  '${event.startDate.hour.toString().padLeft(2, '0')}:${event.startDate.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                if (event.requiresAttendanceConfirmation) ...[
                  const SizedBox(width: 16),
                  Icon(Icons.how_to_reg, size: 16, color: Colors.blue.shade600),
                  const SizedBox(width: 4),
                  Text(
                    'RSVP Required',
                    style: TextStyle(color: Colors.blue.shade600, fontSize: 12),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (event.requiresAttendanceConfirmation)
                  TextButton.icon(
                    onPressed: () => _viewAttendance(event),
                    icon: const Icon(Icons.people, size: 16),
                    label: Text('Attendance (${event.attendanceResponses.length})'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.blue.shade600,
                    ),
                  ),
                TextButton.icon(
                  onPressed: event.isActive ? () => _modifyEvent(event) : null,
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Modify'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.orange.shade600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceTab() {
    final eventsWithAttendance = _allEvents
        .where((event) => event.requiresAttendanceConfirmation && event.isActive)
        .toList();

    if (eventsWithAttendance.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No events with attendance tracking',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create events with attendance confirmation enabled',
              style: TextStyle(
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: eventsWithAttendance.length,
      itemBuilder: (context, index) {
        final event = eventsWithAttendance[index];
        return _buildAttendanceCard(event);
      },
    );
  }

  Widget _buildAttendanceCard(EventModel event) {
    final totalResponses = event.attendanceResponses.length;
    final confirmed = event.attendanceResponses.values
        .where((status) => status == EventAttendanceStatus.confirmed)
        .length;
    final declined = event.attendanceResponses.values
        .where((status) => status == EventAttendanceStatus.declined)
        .length;
    final pending = event.attendanceResponses.values
        .where((status) => status == EventAttendanceStatus.pending)
        .length;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              event.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${event.startDate.day}/${event.startDate.month}/${event.startDate.year} at ${event.startDate.hour.toString().padLeft(2, '0')}:${event.startDate.minute.toString().padLeft(2, '0')}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildAttendanceChip('Confirmed', confirmed, Colors.green),
                const SizedBox(width: 8),
                _buildAttendanceChip('Declined', declined, Colors.red),
                const SizedBox(width: 8),
                _buildAttendanceChip('Pending', pending, Colors.orange),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Responses: $totalResponses',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                ElevatedButton(
                  onPressed: () => _viewAttendance(event),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('View Details'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceChip(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$label: $count',
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    final totalEvents = _allEvents.length;
    final activeEvents = _allEvents.where((e) => e.isActive).length;
    final cancelledEvents = _allEvents.where((e) => !e.isActive).length;
    final eventsWithAttendance = _allEvents.where((e) => e.requiresAttendanceConfirmation).length;

    final eventsByType = <EventType, int>{};
    for (final event in _allEvents) {
      eventsByType[event.type] = (eventsByType[event.type] ?? 0) + 1;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Summary cards
        Row(
          children: [
            Expanded(child: _buildAnalyticsCard('Total Events', totalEvents.toString(), Icons.event, Colors.blue)),
            const SizedBox(width: 12),
            Expanded(child: _buildAnalyticsCard('Active', activeEvents.toString(), Icons.check_circle, Colors.green)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildAnalyticsCard('Cancelled', cancelledEvents.toString(), Icons.cancel, Colors.red)),
            const SizedBox(width: 12),
            Expanded(child: _buildAnalyticsCard('With RSVP', eventsWithAttendance.toString(), Icons.people, Colors.orange)),
          ],
        ),
        const SizedBox(height: 24),

        // Events by type
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Events by Type',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ...eventsByType.entries.map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_getEventTypeLabel(entry.key)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getEventTypeColor(entry.key).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          entry.value.toString(),
                          style: TextStyle(
                            color: _getEventTypeColor(entry.key),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceDetails(EventModel event, ScrollController scrollController) {
    final attendanceEntries = event.attendanceResponses.entries.toList();
    
    if (attendanceEntries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No attendance responses yet',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: attendanceEntries.length,
      itemBuilder: (context, index) {
        final entry = attendanceEntries[index];
        final childId = entry.key;
        final status = entry.value;
        
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getStatusColor(status),
              child: Icon(
                _getStatusIcon(status),
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text('Student ID: $childId'), // In real app, fetch student name
            subtitle: Text(_getStatusText(status)),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _getStatusText(status),
                style: TextStyle(
                  color: _getStatusColor(status),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getStatusColor(EventAttendanceStatus status) {
    switch (status) {
      case EventAttendanceStatus.confirmed:
        return Colors.green;
      case EventAttendanceStatus.declined:
        return Colors.red;
      case EventAttendanceStatus.pending:
        return Colors.orange;
      case EventAttendanceStatus.noResponse:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(EventAttendanceStatus status) {
    switch (status) {
      case EventAttendanceStatus.confirmed:
        return Icons.check;
      case EventAttendanceStatus.declined:
        return Icons.close;
      case EventAttendanceStatus.pending:
        return Icons.schedule;
      case EventAttendanceStatus.noResponse:
        return Icons.help_outline;
    }
  }

  String _getStatusText(EventAttendanceStatus status) {
    switch (status) {
      case EventAttendanceStatus.confirmed:
        return 'Confirmed';
      case EventAttendanceStatus.declined:
        return 'Declined';
      case EventAttendanceStatus.pending:
        return 'Pending';
      case EventAttendanceStatus.noResponse:
        return 'No Response';
    }
  }

  void _viewAttendance(EventModel event) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade600,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Attendance: ${event.title}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _buildAttendanceDetails(event, scrollController),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getEventTypeLabel(EventType type) {
    switch (type) {
      case EventType.academic:
        return 'Academic';
      case EventType.sports:
        return 'Sports';
      case EventType.cultural:
        return 'Cultural';
      case EventType.meeting:
        return 'Meeting';
      case EventType.holiday:
        return 'Holiday';
      case EventType.detention:
        return 'Detention';
      case EventType.reminder:
        return 'Reminder';
      case EventType.achievement:
        return 'Achievement';
    }
  }

  Color _getEventTypeColor(EventType type) {
    switch (type) {
      case EventType.academic:
        return Colors.blue;
      case EventType.sports:
        return Colors.green;
      case EventType.cultural:
        return Colors.purple;
      case EventType.meeting:
        return Colors.orange;
      case EventType.holiday:
        return Colors.red;
      case EventType.detention:
        return Colors.brown;
      case EventType.reminder:
        return Colors.grey;
      case EventType.achievement:
        return Colors.amber;
    }
  }
}

// Placeholder for event creation screen
class EventCreationScreen extends StatelessWidget {
  final String schoolId;
  final String createdBy;

  const EventCreationScreen({
    super.key,
    required this.schoolId,
    required this.createdBy,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Event'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text('Event Creation Form\n(To be implemented)'),
      ),
    );
  }
}