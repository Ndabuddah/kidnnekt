import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/kidnekt_logo.dart';
import '../../services/event_service.dart';
import '../../services/auth_service.dart';
import '../../models/event_model.dart';
import '../../models/user_model.dart';

class EventCreationScreen extends StatefulWidget {
  final String? schoolId;
  final String? createdBy;
  
  const EventCreationScreen({Key? key, this.schoolId, this.createdBy}) : super(key: key);

  @override
  State<EventCreationScreen> createState() => _EventCreationScreenState();
}

class _EventCreationScreenState extends State<EventCreationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final EventService _eventService = EventService();
  final AuthService _authService = AuthService();
  
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  String _selectedType = 'academic';
  String _selectedRecipient = 'all';
  bool _isLoading = false;

  final List<String> _eventTypes = [
    'academic',
    'sports',
    'cultural',
    'meeting',
    'holiday',
    'detention',
    'reminder',
    'achievement'
  ];

  final List<String> _recipientTypes = [
    'all',
    'grade_5',
    'grade_6',
    'grade_7',
    'grade_8',
    'specific_students'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryAccent,
        elevation: 0,
        title: const Text('Create Event', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white),
            onPressed: () {
              // TODO: Show help dialog
            },
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Header Card with enhanced design
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryAccent.withOpacity(0.1),
                    AppColors.actionButton.withOpacity(0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.primaryAccent.withOpacity(0.2)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    const KidNektLogoSmall(size: 44),
                    const SizedBox(height: 20),
                    Text('Create Amazing Event', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.primaryAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    )),
                    const SizedBox(height: 8),
                    Text('Let\'s make school fun! 🎉', style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Event Type Selection with enhanced styling
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryAccent.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.category, color: AppColors.primaryAccent, size: 24),
                        const SizedBox(width: 12),
                        Text('Event Type', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.primaryAccent,
                          fontWeight: FontWeight.bold,
                        )),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _eventTypes.map((type) => _buildTypeChip(type)).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Event Details with enhanced styling
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryAccent.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.edit_note, color: AppColors.primaryAccent, size: 24),
                        const SizedBox(width: 12),
                        Text('Event Details', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.primaryAccent,
                          fontWeight: FontWeight.bold,
                        )),
                      ],
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'Event Title',
                        hintText: 'Enter a catchy title...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        filled: true,
                        fillColor: AppColors.background,
                        prefixIcon: const Icon(Icons.title, color: AppColors.primaryAccent),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: AppColors.primaryAccent, width: 2),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter an event title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: 'Description',
                        hintText: 'Tell parents what this event is about...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        filled: true,
                        fillColor: AppColors.background,
                        prefixIcon: const Icon(Icons.description, color: AppColors.primaryAccent),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: AppColors.primaryAccent, width: 2),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a description';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Date & Time with improved containers
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryAccent.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.schedule, color: AppColors.primaryAccent, size: 24),
                        const SizedBox(width: 12),
                        Text('Date & Time', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.primaryAccent,
                          fontWeight: FontWeight.bold,
                        )),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDatePicker(),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildTimePicker(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Recipients with enhanced styling
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryAccent.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.people, color: AppColors.primaryAccent, size: 24),
                        const SizedBox(width: 12),
                        Text('Recipients', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.primaryAccent,
                          fontWeight: FontWeight.bold,
                        )),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _recipientTypes.map((recipient) => _buildRecipientChip(recipient)).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 36),

            // Enhanced Create Button
            Container(
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryAccent,
                    AppColors.actionButton,
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryAccent.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: _isLoading ? null : _createEvent,
                child: _isLoading
                    ? const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add_circle_outline, size: 24),
                          const SizedBox(width: 12),
                          Text('Create Event', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: Colors.white,
                          )),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChip(String type) {
    final isSelected = _selectedType == type;
    final icon = _getTypeIcon(type);
    final label = _getTypeLabel(type);
    final color = _getTypeColor(type);

    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color, width: 2),
          boxShadow: isSelected ? [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ] : [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isSelected ? Colors.white : color, size: 22),
            const SizedBox(width: 10),
            Text(label, style: TextStyle(
              color: isSelected ? Colors.white : color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipientChip(String recipient) {
    final isSelected = _selectedRecipient == recipient;
    final label = _getRecipientLabel(recipient);

    return GestureDetector(
      onTap: () => setState(() => _selectedRecipient = recipient),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryAccent : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.primaryAccent, width: 2),
          boxShadow: isSelected ? [
            BoxShadow(
              color: AppColors.primaryAccent.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ] : [
            BoxShadow(
              color: AppColors.primaryAccent.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(label, style: TextStyle(
          color: isSelected ? Colors.white : AppColors.primaryAccent,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        )),
      ),
    );
  }

  Widget _buildDatePicker() {
    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (date != null) {
          setState(() => _selectedDate = date);
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primaryAccent.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today, color: AppColors.primaryAccent, size: 20),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  fontSize: 16,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePicker() {
    return GestureDetector(
      onTap: () async {
        final time = await showTimePicker(
          context: context,
          initialTime: _selectedTime,
        );
        if (time != null) {
          setState(() => _selectedTime = time);
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primaryAccent.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.access_time, color: AppColors.primaryAccent, size: 20),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                _selectedTime.format(context),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  fontSize: 16,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'academic': return Icons.school;
      case 'sports': return Icons.sports;
      case 'cultural': return Icons.theater_comedy;
      case 'meeting': return Icons.people;
      case 'holiday': return Icons.celebration;
      case 'detention': return Icons.warning;
      case 'reminder': return Icons.notifications;
      case 'achievement': return Icons.emoji_events;
      default: return Icons.event;
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'academic': return 'Academic';
      case 'sports': return 'Sports';
      case 'cultural': return 'Cultural';
      case 'meeting': return 'Meeting';
      case 'holiday': return 'Holiday';
      case 'detention': return 'Detention';
      case 'reminder': return 'Reminder';
      case 'achievement': return 'Achievement';
      default: return 'Academic';
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'academic': return AppColors.primaryAccent;
      case 'sports': return Colors.green;
      case 'cultural': return Colors.purple;
      case 'meeting': return AppColors.actionButton;
      case 'holiday': return Colors.pink;
      case 'detention': return Colors.orange;
      case 'reminder': return AppColors.highlightInfo;
      case 'achievement': return Colors.amber;
      default: return AppColors.primaryAccent;
    }
  }

  String _getRecipientLabel(String recipient) {
    switch (recipient) {
      case 'all': return 'All Students';
      case 'grade_5': return 'Grade 5';
      case 'grade_6': return 'Grade 6';
      case 'grade_7': return 'Grade 7';
      case 'grade_8': return 'Grade 8';
      case 'specific_students': return 'Specific Students';
      default: return 'All Students';
    }
  }

  void _createEvent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Get current user data or use provided parameters
      final user = _authService.currentUser;
      final userData = await _authService.getCurrentUserData();
      
      if (user == null || userData == null) {
        throw Exception('User not authenticated');
      }

      // Use provided schoolId or fall back to user's schoolId
      final schoolId = widget.schoolId ?? userData.schoolId;
      final createdBy = widget.createdBy ?? user.uid;
      
      if (schoolId == null) {
        throw Exception('User not associated with a school');
      }

      // Create event date/time
      final eventDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      // Create target audience based on selection
      EventTargetAudience targetAudience;
      if (_selectedRecipient == 'all') {
        targetAudience = EventTargetAudience(isSchoolWide: true);
      } else if (_selectedRecipient.startsWith('grade_')) {
        final grade = _selectedRecipient.replaceFirst('grade_', '');
        targetAudience = EventTargetAudience(grades: [grade]);
      } else {
        // For specific students, we'll need to implement a student selection UI
        // For now, default to school-wide
        targetAudience = EventTargetAudience(isSchoolWide: true);
      }

      // Create event model
      final event = EventModel(
        id: '', // Will be set by the service
        schoolId: schoolId,
        createdBy: createdBy,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        type: EventType.values.firstWhere(
          (e) => e.toString().split('.').last == _selectedType,
          orElse: () => EventType.academic,
        ),
        startDate: eventDateTime,
        endDate: eventDateTime.add(const Duration(hours: 1)), // Default 1 hour duration
        targetAudience: targetAudience,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Create the event (this will also trigger notifications)
      final eventId = await _eventService.createEvent(event);

      setState(() => _isLoading = false);

      // Show success dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.actionButton, size: 32),
              const SizedBox(width: 12),
              const Text('Success!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Event "${_titleController.text}" has been created successfully!'),
              const SizedBox(height: 12),
              Text(
                'Notifications have been sent to ${_getNotificationTargetText()}',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Great!'),
            ),
          ],
        ),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create event: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _getNotificationTargetText() {
    switch (_selectedRecipient) {
      case 'all':
        return 'all parents in the school';
      case 'grade_5':
        return 'parents of Grade 5 students';
      case 'grade_6':
        return 'parents of Grade 6 students';
      case 'grade_7':
        return 'parents of Grade 7 students';
      case 'grade_8':
        return 'parents of Grade 8 students';
      case 'specific_students':
        return 'parents of selected students';
      default:
        return 'relevant parents';
    }
  }
}