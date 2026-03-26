import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../models/task_status.dart';
import '../providers/task_providers.dart';

class CreateTaskScreen extends ConsumerStatefulWidget {
  final Task? taskToEdit;

  const CreateTaskScreen({super.key, this.taskToEdit});

  @override
  ConsumerState<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends ConsumerState<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TaskStatus _selectedStatus = TaskStatus.todo;
  Task? _selectedBlockedByTask;
  bool _isLoading = false;

  SharedPreferences? _prefs;

  // Draft keys
  static const String _draftTitleKey = 'draft_title';
  static const String _draftDescriptionKey = 'draft_description';

  @override
  void initState() {
    super.initState();

    // If editing a task, pre-fill with existing data (ignore drafts)
    if (widget.taskToEdit != null) {
      _initializeForEditing();
    } else {
      // Only load drafts when creating a new task
      _initializeSharedPreferences();
    }

    _setupTextListeners();
  }

  void _initializeForEditing() {
    final task = widget.taskToEdit!;
    _titleController.text = task.title;
    _descriptionController.text = task.description;
    _selectedDate = task.dueDate;
    _selectedStatus = task.status;
    _selectedBlockedByTask = task.blockedBy.value;
  }

  Future<void> _initializeSharedPreferences() async {
    _prefs = await SharedPreferences.getInstance();

    // Load drafts if they exist
    final draftTitle = _prefs?.getString(_draftTitleKey) ?? '';
    final draftDescription = _prefs?.getString(_draftDescriptionKey) ?? '';

    if (draftTitle.isNotEmpty) {
      _titleController.text = draftTitle;
    }
    if (draftDescription.isNotEmpty) {
      _descriptionController.text = draftDescription;
    }
  }

  void _setupTextListeners() {
    // Only save drafts when creating new tasks, not when editing
    if (widget.taskToEdit == null) {
      _titleController.addListener(() {
        _prefs?.setString(_draftTitleKey, _titleController.text);
      });

      _descriptionController.addListener(() {
        _prefs?.setString(_draftDescriptionKey, _descriptionController.text);
      });
    }
  }

  Future<void> _clearDrafts() async {
    await _prefs?.remove(_draftTitleKey);
    await _prefs?.remove(_draftDescriptionKey);
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: Theme.of(context).colorScheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Mandatory 2-second delay requirement for both create and update
      await Future.delayed(const Duration(seconds: 2));

      if (widget.taskToEdit != null) {
        // Update existing task
        final updatedTask = widget.taskToEdit!;
        updatedTask.title = _titleController.text.trim();
        updatedTask.description = _descriptionController.text.trim();
        updatedTask.dueDate = _selectedDate;
        updatedTask.status = _selectedStatus;

        // Update blocked by relationship
        updatedTask.blockedBy.value = _selectedBlockedByTask;

        // Update the task using Riverpod provider
        await ref.read(taskListProvider.notifier).updateTask(updatedTask);

        if (mounted) {
          // Show success message for update
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Task updated successfully!'),
              backgroundColor: Theme.of(context).colorScheme.primary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      } else {
        // Create new task
        final task = Task(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          dueDate: _selectedDate,
          status: _selectedStatus,
          sortIndex: 0, // New tasks start at the top
        );

        // Set blocked by relationship if selected
        if (_selectedBlockedByTask != null) {
          task.blockedBy.value = _selectedBlockedByTask;
        }

        // Save the task using Riverpod provider
        await ref.read(taskListProvider.notifier).createTask(task);

        // Clear drafts after successful creation (not needed for updates)
        await _clearDrafts();

        if (mounted) {
          // Show success message for creation
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Task created successfully!'),
              backgroundColor: Theme.of(context).colorScheme.primary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      }

      if (mounted) {
        // Navigate back
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        final action = widget.taskToEdit != null ? 'updating' : 'creating';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error $action task: $error'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(taskListProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        title: Text(
          widget.taskToEdit != null ? 'Edit Task' : 'Create New Task',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Theme.of(context).colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _isLoading ? null : () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title Field
              _buildSectionTitle('Task Title'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                enabled: !_isLoading,
                decoration: InputDecoration(
                  hintText: 'Enter task title...',
                  prefixIcon: const Icon(Icons.title),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title is required';
                  }
                  return null;
                },
                textCapitalization: TextCapitalization.sentences,
              ),

              const SizedBox(height: 24),

              // Description Field
              _buildSectionTitle('Description'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                enabled: !_isLoading,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Enter task description...',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 60),
                    child: Icon(Icons.description),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Description is required';
                  }
                  return null;
                },
                textCapitalization: TextCapitalization.sentences,
              ),

              const SizedBox(height: 24),

              // Due Date Field
              _buildSectionTitle('Due Date'),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  enabled: !_isLoading,
                  leading: Icon(
                    Icons.calendar_today,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(
                    DateFormat('EEEE, MMMM dd, yyyy').format(_selectedDate),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: _isLoading ? null : _selectDate,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Status Dropdown
              _buildSectionTitle('Status'),
              const SizedBox(height: 8),
              DropdownButtonFormField<TaskStatus>(
                initialValue: _selectedStatus,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.flag),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                ),
                items: TaskStatus.values.map((status) {
                  return DropdownMenuItem<TaskStatus>(
                    value: status,
                    child: Row(
                      children: [
                        _getStatusIcon(status),
                        const SizedBox(width: 8),
                        Text(_getStatusDisplayName(status)),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: _isLoading
                    ? null
                    : (TaskStatus? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedStatus = newValue;
                          });
                        }
                      },
              ),

              const SizedBox(height: 24),

              // Blocked By Dropdown (SAFE ID FIX)
              _buildSectionTitle('Blocked By (Optional)'),
              const SizedBox(height: 8),
              tasksAsync.when(
                data: (allTasks) {
                  // 1. Prevent a task from blocking itself in Edit Mode
                  final availableTasks = allTasks.where((t) {
                    return widget.taskToEdit == null ||
                        t.id != widget.taskToEdit!.id;
                  }).toList();

                  // 2. Fix the Memory Reference Crash by matching ID
                  Task? safeDropdownValue;
                  if (_selectedBlockedByTask != null) {
                    try {
                      safeDropdownValue = availableTasks.firstWhere(
                        (t) => t.id == _selectedBlockedByTask!.id,
                      );
                    } catch (e) {
                      safeDropdownValue = null; // Fallback if task was deleted
                    }
                  }

                  return DropdownButtonFormField<Task?>(
                    isExpanded: true,
                    initialValue:
                        safeDropdownValue, // Fixed deprecation warning
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.block),
                      hintText: 'Select a blocking task...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                    ),
                    items: [
                      const DropdownMenuItem<Task?>(
                        value: null,
                        child: Text('None'),
                      ),
                      ...availableTasks.map((task) {
                        return DropdownMenuItem<Task?>(
                          value: task,
                          child: Text(
                            '${task.title} (${_getStatusDisplayName(task.status)})',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }),
                    ],
                    onChanged: _isLoading
                        ? null
                        : (Task? newValue) {
                            setState(() {
                              _selectedBlockedByTask = newValue;
                            });
                          },
                  );
                },
                loading: () => Container(
                  height: 56,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(child: CircularProgressIndicator()),
                ),
                error: (error, stackTrace) => Container(
                  height: 56,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.error,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      'Error loading tasks',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveTask,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.save),
                            const SizedBox(width: 8),
                            Text(
                              widget.taskToEdit != null
                                  ? 'Update Task'
                                  : 'Create Task',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 16),

              // Cancel Button
              SizedBox(
                height: 56,
                child: OutlinedButton(
                  onPressed: _isLoading ? null : () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Cancel',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }

  Icon _getStatusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return const Icon(Icons.radio_button_unchecked, size: 20);
      case TaskStatus.inProgress:
        return const Icon(Icons.hourglass_empty, size: 20);
      case TaskStatus.done:
        return const Icon(Icons.check_circle, size: 20);
    }
  }

  String _getStatusDisplayName(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return 'To Do';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.done:
        return 'Done';
    }
  }
}
