import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../models/child_model.dart';
import '../services/event_service.dart';

class EventAttendanceWidget extends StatefulWidget {
  final EventModel event;
  final ChildModel child;
  final Function()? onAttendanceUpdated;

  const EventAttendanceWidget({
    super.key,
    required this.event,
    required this.child,
    this.onAttendanceUpdated,
  });

  @override
  State<EventAttendanceWidget> createState() => _EventAttendanceWidgetState();
}

class _EventAttendanceWidgetState extends State<EventAttendanceWidget> {
  final EventService _eventService = EventService();
  bool _isLoading = false;
  EventAttendanceStatus? _currentStatus;

  @override
  void initState() {
    super.initState();
    _loadCurrentStatus();
  }

  void _loadCurrentStatus() {
    final response = widget.event.attendanceResponses[widget.child.id];
    if (response != null) {
      setState(() {
        _currentStatus = response;
      });
    }
  }

  Future<void> _updateAttendance(EventAttendanceStatus status) async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      await _eventService.updateEventAttendance(
        eventId: widget.event.id,
        childId: widget.child.id,
        status: status,
      );

      setState(() {
        _currentStatus = status;
      });

      if (widget.onAttendanceUpdated != null) {
        widget.onAttendanceUpdated!();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Attendance updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating attendance: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.event.requiresAttendanceConfirmation) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.how_to_reg,
                  color: Colors.blue.shade600,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Attendance Confirmation',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            Text(
              'Will ${widget.child.fullName} be attending this event?',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),

            // Current status display
            if (_currentStatus != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _getStatusColor(_currentStatus!).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _getStatusColor(_currentStatus!),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getStatusIcon(_currentStatus!),
                      color: _getStatusColor(_currentStatus!),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Current status: ${_getStatusText(_currentStatus!)}',
                      style: TextStyle(
                        color: _getStatusColor(_currentStatus!),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Attendance options
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading 
                        ? null 
                        : () => _updateAttendance(EventAttendanceStatus.confirmed),
                    icon: _isLoading && _currentStatus == EventAttendanceStatus.confirmed
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle),
                    label: const Text('Will Attend'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _currentStatus == EventAttendanceStatus.confirmed
                          ? Colors.green
                          : Colors.green.shade100,
                      foregroundColor: _currentStatus == EventAttendanceStatus.confirmed
                          ? Colors.white
                          : Colors.green.shade700,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading 
                        ? null 
                        : () => _updateAttendance(EventAttendanceStatus.declined),
                    icon: _isLoading && _currentStatus == EventAttendanceStatus.declined
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.cancel),
                    label: const Text('Won\'t Attend'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _currentStatus == EventAttendanceStatus.declined
                          ? Colors.red
                          : Colors.red.shade100,
                      foregroundColor: _currentStatus == EventAttendanceStatus.declined
                          ? Colors.white
                          : Colors.red.shade700,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // No response option
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoading 
                    ? null 
                    : () => _updateAttendance(EventAttendanceStatus.noResponse),
                icon: _isLoading && _currentStatus == EventAttendanceStatus.noResponse
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.help_outline),
                label: const Text('Clear Response'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _currentStatus == EventAttendanceStatus.noResponse
                      ? Colors.grey
                      : Colors.grey.shade100,
                  foregroundColor: _currentStatus == EventAttendanceStatus.noResponse
                      ? Colors.white
                      : Colors.grey.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

            if (_currentStatus != null) ...[
              const SizedBox(height: 12),
              Text(
                'You can change your response anytime before the event.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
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
        return Icons.check_circle;
      case EventAttendanceStatus.declined:
        return Icons.cancel;
      case EventAttendanceStatus.pending:
        return Icons.schedule;
      case EventAttendanceStatus.noResponse:
        return Icons.help_outline;
    }
  }

  String _getStatusText(EventAttendanceStatus status) {
    switch (status) {
      case EventAttendanceStatus.confirmed:
        return 'Will Attend';
      case EventAttendanceStatus.declined:
        return 'Won\'t Attend';
      case EventAttendanceStatus.pending:
        return 'Pending Response';
      case EventAttendanceStatus.noResponse:
        return 'No Response';
    }
  }
}