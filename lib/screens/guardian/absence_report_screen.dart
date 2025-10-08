import 'package:flutter/material.dart';
import '../../models/child_model.dart';
import '../../widgets/absence_report_widget.dart';
import '../../theme/app_theme.dart';

class AbsenceReportScreen extends StatefulWidget {
  final ChildModel? selectedChild;
  final List<ChildModel> children;

  const AbsenceReportScreen({
    Key? key,
    this.selectedChild,
    required this.children,
  }) : super(key: key);

  @override
  State<AbsenceReportScreen> createState() => _AbsenceReportScreenState();
}

class _AbsenceReportScreenState extends State<AbsenceReportScreen> {
  ChildModel? _selectedChild;

  @override
  void initState() {
    super.initState();
    _selectedChild = widget.selectedChild ?? (widget.children.isNotEmpty ? widget.children.first : null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Absence'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: widget.children.isEmpty
          ? _buildNoChildrenState()
          : Column(
              children: [
                if (widget.children.length > 1) _buildChildSelector(),
                Expanded(
                  child: _selectedChild != null
                      ? SingleChildScrollView(
                          child: AbsenceReportWidget(
                            child: _selectedChild!,
                            onAbsenceReported: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Absence report submitted successfully!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              Navigator.pop(context);
                            },
                          ),
                        )
                      : _buildNoChildSelectedState(),
                ),
              ],
            ),
    );
  }

  Widget _buildChildSelector() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonFormField<ChildModel>(
        value: _selectedChild,
        decoration: const InputDecoration(
          labelText: 'Select Child',
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
        items: widget.children.map((child) => DropdownMenuItem(
          value: child,
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primaryAccent,
                child: Text(
                  child.firstName.isNotEmpty ? child.firstName[0].toUpperCase() : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      child.fullName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      child.gradeDisplayName,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )).toList(),
        onChanged: (child) {
          setState(() {
            _selectedChild = child;
          });
        },
      ),
    );
  }

  Widget _buildNoChildrenState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.child_care,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No Children Found',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please add a child first before reporting an absence.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Go Back'),
          ),
        ],
      ),
    );
  }

  Widget _buildNoChildSelectedState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person_search,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No Child Selected',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please select a child to report absence for.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}