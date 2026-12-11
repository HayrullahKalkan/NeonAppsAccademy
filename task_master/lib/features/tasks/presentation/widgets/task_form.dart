import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:task_master/features/tasks/domain/entities/task.dart';
import 'package:task_master/features/tasks/presentation/cubit/task_cubit.dart';
import 'package:task_master/features/tasks/presentation/cubit/task_state.dart';

class TaskForm extends StatefulWidget {
  final Task? task;

  const TaskForm({super.key, this.task});

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  DateTime? _dueDate;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.task?.title ?? '');

    _descriptionController = TextEditingController(
      text: widget.task?.description ?? '',
    );

    _dueDate = widget.task?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  DateTime get _initialPickerDate {
    final date = _dueDate ?? DateTime.now();
    final first = DateTime(1900);
    final last = DateTime(2100, 12, 31);
    if (date.isBefore(first)) return first;
    if (date.isAfter(last)) return last;
    return date;
  }

  Future<void> _selectDueDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
      initialDate: _initialPickerDate,
    );

    if (!mounted || selectedDate == null) return;

    setState(() {
      _dueDate = selectedDate;
    });
  }

  void _clearDueDate() {
    setState(() {
      _dueDate = null;
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();

    final cubit = context.read<TaskCubit>();

    final success = await cubit.saveTask(
      title: _titleController.text,
      description: _descriptionController.text,
      dueDate: _dueDate,
      existingTask: widget.task,
    );

    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;

    if (success) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(cubit.state.actionError ?? 'Unable to save task.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<TaskCubit, TaskState, bool>(
      selector: (state) => state.isBusy,
      builder: (context, isBusy) {
        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TaskFormHeader(isEditing: _isEditing),
                const SizedBox(height: 32),

                Text(
                  'Task title',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),

                TextFormField(
                  controller: _titleController,
                  enabled: !isBusy,
                  textInputAction: TextInputAction.next,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    hintText: 'Enter task title',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a task title.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),

                Text(
                  'Description',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),

                TextFormField(
                  controller: _descriptionController,
                  enabled: !isBusy,
                  maxLines: 5,
                  maxLength: 500,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    hintText: 'Write task details...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  'Due date',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),

                _DueDateField(
                  date: _dueDate,
                  onSelect: isBusy ? null : _selectDueDate,
                  onClear: isBusy ? null : _clearDueDate,
                ),

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: isBusy ? null : _submit,
                    child: isBusy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_isEditing ? 'Save Changes' : 'Create Task'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TaskFormHeader extends StatelessWidget {
  final bool isEditing;

  const _TaskFormHeader({required this.isEditing});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isEditing ? Icons.edit_note_rounded : Icons.assignment_add,
              size: 40,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isEditing ? 'Update your task' : 'Create a task',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isEditing
                ? 'Keep your plans up to date.'
                : 'Plan your next achievement.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _DueDateField extends StatelessWidget {
  final DateTime? date;
  final VoidCallback? onSelect;
  final VoidCallback? onClear;

  const _DueDateField({
    required this.date,
    required this.onSelect,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final selectedDate = date;

    final label = selectedDate == null
        ? 'Select date (optional)'
        : MaterialLocalizations.of(context).formatMediumDate(selectedDate);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onSelect,
        leading: const Icon(Icons.calendar_today_outlined),
        title: Text(label),
        trailing: selectedDate == null
            ? const Icon(Icons.chevron_right)
            : IconButton(
                tooltip: 'Clear due date',
                onPressed: onClear,
                icon: const Icon(Icons.close),
              ),
      ),
    );
  }
}
