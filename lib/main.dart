import 'package:flutter/material.dart';

void main() {
  runApp(const NotespaceApp());
}

class NotespaceApp extends StatelessWidget {
  const NotespaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notespace',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.ink,
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 30,
            height: 1.1,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
          headlineSmall: TextStyle(
            fontSize: 22,
            height: 1.18,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            height: 1.25,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            height: 1.45,
            color: AppColors.slate,
          ),
          labelMedium: TextStyle(
            fontSize: 12,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: AppColors.muted,
          ),
        ),
      ),
      home: const MobileWorkspaceScreen(),
    );
  }
}

class MobileWorkspaceScreen extends StatefulWidget {
  const MobileWorkspaceScreen({super.key});

  @override
  State<MobileWorkspaceScreen> createState() => _MobileWorkspaceScreenState();
}

class _MobileWorkspaceScreenState extends State<MobileWorkspaceScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<WorkspacePage> _pages;
  late List<BoardTask> _tasks;
  int _selectedNav = 0;
  int _selectedQuickAction = 0;
  String? _selectedPageId;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _pages = List.of(seedPages);
    _tasks = List.of(seedTasks);
    _selectedPageId = _pages.first.id;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  WorkspacePage? get _selectedPage {
    if (_pages.isEmpty) {
      return null;
    }

    return _pages.cast<WorkspacePage?>().firstWhere(
      (page) => page?.id == _selectedPageId,
      orElse: () => _pages.first,
    );
  }

  List<WorkspacePage> get _filteredPages {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) {
      return _pages;
    }

    return _pages.where((page) {
      final searchable = [
        page.title,
        page.subtitle,
        page.heading,
        page.body,
        ...page.blocks,
        ...page.tags,
      ].join(' ').toLowerCase();
      return searchable.contains(query);
    }).toList();
  }

  List<BoardTask> get _filteredTasks {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) {
      return _tasks;
    }

    return _tasks.where((task) {
      return '${task.title} ${task.status}'.toLowerCase().contains(query);
    }).toList();
  }

  void _selectPage(String id) {
    setState(() {
      _selectedPageId = id;
      _selectedNav = 0;
    });
  }

  Future<void> _createPage({WorkspacePage? template}) async {
    final index = _pages.length;
    final page = await _openPageSheet(
      page:
          template ??
          WorkspacePage(
            id: _newId(),
            title: 'Untitled page',
            subtitle: 'New mobile workspace page',
            updated: 'Now',
            heading: 'Untitled',
            body: 'Start writing your notes here.',
            blocks: const ['Tap edit to update this page.'],
            tags: const ['Draft'],
            icon: pageIcons[index % pageIcons.length],
            tint: pageTints[index % pageTints.length],
          ),
      title: 'Create page',
    );

    if (page == null) {
      return;
    }

    setState(() {
      _pages.insert(0, page.copyWith(updated: 'Now'));
      _selectedPageId = page.id;
      _selectedNav = 0;
    });
  }

  Future<void> _editPage(WorkspacePage page) async {
    final updated = await _openPageSheet(page: page, title: 'Edit page');
    if (updated == null) {
      return;
    }

    setState(() {
      final index = _pages.indexWhere((item) => item.id == page.id);
      if (index != -1) {
        _pages[index] = updated.copyWith(updated: 'Now');
      }
    });
  }

  Future<void> _deletePage(WorkspacePage page) async {
    final confirmed = await _confirmDelete(
      title: 'Delete page?',
      message: '"${page.title}" will be removed from this workspace.',
    );
    if (!confirmed) {
      return;
    }

    setState(() {
      _pages.removeWhere((item) => item.id == page.id);
      _selectedPageId = _pages.isEmpty ? null : _pages.first.id;
    });
  }

  Future<void> _createTask() async {
    final task = await _openTaskSheet(
      task: BoardTask(
        id: _newId(),
        title: 'New task',
        status: 'Todo',
        color: taskColors[_tasks.length % taskColors.length],
      ),
      title: 'Create task',
    );

    if (task == null) {
      return;
    }

    setState(() {
      _tasks.insert(0, task);
      _selectedNav = 2;
    });
  }

  Future<void> _editTask(BoardTask task) async {
    final updated = await _openTaskSheet(task: task, title: 'Edit task');
    if (updated == null) {
      return;
    }

    setState(() {
      final index = _tasks.indexWhere((item) => item.id == task.id);
      if (index != -1) {
        _tasks[index] = updated;
      }
    });
  }

  Future<void> _deleteTask(BoardTask task) async {
    final confirmed = await _confirmDelete(
      title: 'Delete task?',
      message: '"${task.title}" will be removed from the board.',
    );
    if (!confirmed) {
      return;
    }

    setState(() => _tasks.removeWhere((item) => item.id == task.id));
  }

  Future<WorkspacePage?> _openPageSheet({
    required WorkspacePage page,
    required String title,
  }) {
    final titleController = TextEditingController(text: page.title);
    final subtitleController = TextEditingController(text: page.subtitle);
    final headingController = TextEditingController(text: page.heading);
    final bodyController = TextEditingController(text: page.body);
    final tagsController = TextEditingController(text: page.tags.join(', '));
    final blocksController = TextEditingController(
      text: page.blocks.join('\n'),
    );
    final formKey = GlobalKey<FormState>();

    return showModalBottomSheet<WorkspacePage>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        return _FormSheet(
          title: title,
          child: Form(
            key: formKey,
            child: Column(
              children: [
                _TextInput(
                  controller: titleController,
                  label: 'Page title',
                  validator: _required,
                ),
                _TextInput(
                  controller: subtitleController,
                  label: 'Subtitle',
                  validator: _required,
                ),
                _TextInput(
                  controller: headingController,
                  label: 'Heading',
                  validator: _required,
                ),
                _TextInput(
                  controller: bodyController,
                  label: 'Summary',
                  maxLines: 3,
                  validator: _required,
                ),
                _TextInput(
                  controller: tagsController,
                  label: 'Tags, separated by comma',
                ),
                _TextInput(
                  controller: blocksController,
                  label: 'Blocks, one per line',
                  maxLines: 5,
                  validator: _required,
                ),
                const SizedBox(height: 12),
                _PrimaryButton(
                  label: 'Save page',
                  icon: Icons.check_rounded,
                  onPressed: () {
                    if (!formKey.currentState!.validate()) {
                      return;
                    }

                    Navigator.of(context).pop(
                      page.copyWith(
                        title: titleController.text.trim(),
                        subtitle: subtitleController.text.trim(),
                        heading: headingController.text.trim(),
                        body: bodyController.text.trim(),
                        tags: _splitTags(tagsController.text),
                        blocks: _splitLines(blocksController.text),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      titleController.dispose();
      subtitleController.dispose();
      headingController.dispose();
      bodyController.dispose();
      tagsController.dispose();
      blocksController.dispose();
    });
  }

  Future<BoardTask?> _openTaskSheet({
    required BoardTask task,
    required String title,
  }) {
    final titleController = TextEditingController(text: task.title);
    final formKey = GlobalKey<FormState>();
    var status = task.status;

    return showModalBottomSheet<BoardTask>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return _FormSheet(
              title: title,
              child: Form(
                key: formKey,
                child: Column(
                  children: [
                    _TextInput(
                      controller: titleController,
                      label: 'Task title',
                      validator: _required,
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: status,
                      decoration: _fieldDecoration('Status'),
                      items: taskStatuses.map((item) {
                        return DropdownMenuItem(value: item, child: Text(item));
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => status = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    _PrimaryButton(
                      label: 'Save task',
                      icon: Icons.check_rounded,
                      onPressed: () {
                        if (!formKey.currentState!.validate()) {
                          return;
                        }

                        Navigator.of(context).pop(
                          task.copyWith(
                            title: titleController.text.trim(),
                            status: status,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(titleController.dispose);
  }

  Future<bool> _confirmDelete({
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  void _handleQuickAction(int index) {
    setState(() => _selectedQuickAction = index);

    switch (index) {
      case 0:
        _createPage();
      case 1:
        setState(() => _selectedNav = 2);
      case 2:
        _createPage(template: pageTemplate);
      case 3:
        _showMessage('Calendar view is ready for future integration.');
    }
  }

  void _resetWorkspace() {
    setState(() {
      _pages = List.of(seedPages);
      _tasks = List.of(seedTasks);
      _selectedPageId = _pages.first.id;
      _selectedNav = 0;
      _query = '';
      _searchController.clear();
    });
    _showMessage('Workspace reset to dummy data.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedPage = _selectedPage;
    final filteredPages = _filteredPages;
    final filteredTasks = _filteredTasks;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _TopBar(
              onNotify: () => _showMessage('No new notifications.'),
              onReset: _resetWorkspace,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 106),
                children: [
                  _WorkspaceHeader(
                    pageCount: _pages.length,
                    taskCount: _tasks.length,
                    memberCount: 6,
                  ),
                  const SizedBox(height: 16),
                  _SearchField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    onClear: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  ),
                  const SizedBox(height: 16),
                  _QuickActions(
                    actions: quickActions,
                    selectedIndex: _selectedQuickAction,
                    onSelected: _handleQuickAction,
                  ),
                  const SizedBox(height: 20),
                  if (_selectedNav == 0 || _selectedNav == 1) ...[
                    _SectionTitle(
                      title: _query.isEmpty ? 'Recent pages' : 'Search pages',
                      action: '${filteredPages.length} items',
                    ),
                    const SizedBox(height: 10),
                    if (filteredPages.isEmpty)
                      _EmptyState(
                        title: 'No pages found',
                        message: 'Create a page or try another keyword.',
                        actionLabel: 'New page',
                        onAction: _createPage,
                      )
                    else
                      ...filteredPages.map(
                        (page) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _PageTile(
                            page: page,
                            isSelected: selectedPage?.id == page.id,
                            onTap: () => _selectPage(page.id),
                            onEdit: () => _editPage(page),
                            onDelete: () => _deletePage(page),
                          ),
                        ),
                      ),
                    if (selectedPage != null) ...[
                      const SizedBox(height: 12),
                      _EditorPreview(
                        page: selectedPage,
                        onEdit: () => _editPage(selectedPage),
                        onDelete: () => _deletePage(selectedPage),
                      ),
                    ],
                    const SizedBox(height: 18),
                    _TaskBoard(
                      tasks: filteredTasks,
                      onAdd: _createTask,
                      onEdit: _editTask,
                      onDelete: _deleteTask,
                    ),
                  ] else if (_selectedNav == 2) ...[
                    _TaskBoard(
                      tasks: filteredTasks,
                      onAdd: _createTask,
                      onEdit: _editTask,
                      onDelete: _deleteTask,
                    ),
                  ] else ...[
                    _ProfilePanel(
                      pageCount: _pages.length,
                      taskCount: _tasks.length,
                      onReset: _resetWorkspace,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _selectedNav == 2 ? _createTask : _createPage,
        elevation: 0,
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded),
      ),
      bottomNavigationBar: _BottomNavigation(
        selectedIndex: _selectedNav,
        onSelected: (index) => setState(() => _selectedNav = index),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onNotify, required this.onReset});

  final VoidCallback onNotify;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Text(
              'N',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notespace',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Product team workspace',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          _IconButton(icon: Icons.notifications_none_rounded, onTap: onNotify),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            color: Colors.white,
            icon: const Icon(Icons.more_horiz_rounded, color: AppColors.ink),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            onSelected: (value) {
              if (value == 'reset') {
                onReset();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'reset', child: Text('Reset dummy data')),
            ],
          ),
        ],
      ),
    );
  }
}

class _WorkspaceHeader extends StatelessWidget {
  const _WorkspaceHeader({
    required this.pageCount,
    required this.taskCount,
    required this.memberCount,
  });

  final int pageCount;
  final int taskCount;
  final int memberCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.yellowSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.auto_stories_rounded),
              ),
              const Spacer(),
              _AvatarStack(count: memberCount),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Today in your workspace',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            '$pageCount pages, $taskCount tasks, and every item can be created, edited, or deleted.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _MetricPill(
                icon: Icons.description_outlined,
                value: '$pageCount docs',
              ),
              const SizedBox(width: 8),
              _MetricPill(
                icon: Icons.check_circle_outline,
                value: '$taskCount tasks',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search pages, tasks, notes...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: controller.text.isEmpty
            ? const Icon(Icons.tune_rounded)
            : IconButton(
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
              ),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.ink, width: 1.2),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.actions,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<QuickAction> actions;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final action = actions[index];
          final selected = selectedIndex == index;

          return GestureDetector(
            onTap: () => onSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 116,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: selected ? AppColors.ink : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: selected ? AppColors.ink : AppColors.line,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    action.icon,
                    color: selected ? Colors.white : action.color,
                    size: 22,
                  ),
                  Text(
                    action.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? Colors.white : AppColors.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemCount: actions.length,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.action});

  final String title;
  final String action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        Text(
          action,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _PageTile extends StatelessWidget {
  const _PageTile({
    required this.page,
    required this.isSelected,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final WorkspacePage page;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.cream : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.ink : AppColors.line,
            width: isSelected ? 1.3 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: page.tint,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(page.icon, color: AppColors.ink, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    page.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    page.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              page.updated,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            _ItemMenu(onEdit: onEdit, onDelete: onDelete),
          ],
        ),
      ),
    );
  }
}

class _EditorPreview extends StatelessWidget {
  const _EditorPreview({
    required this.page,
    required this.onEdit,
    required this.onDelete,
  });

  final WorkspacePage page;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: page.tint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(page.icon, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  page.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              _IconButton(icon: Icons.edit_outlined, onTap: onEdit),
              const SizedBox(width: 8),
              _IconButton(icon: Icons.delete_outline_rounded, onTap: onDelete),
            ],
          ),
          const SizedBox(height: 16),
          Text(page.heading, style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 12),
          Text(page.body, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: page.tags.map((tag) => _Tag(label: tag)).toList(),
          ),
          const SizedBox(height: 18),
          ...page.blocks.map(
            (block) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _DocumentBlock(block: block),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentBlock extends StatelessWidget {
  const _DocumentBlock({required this.block});

  final String block;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          margin: const EdgeInsets.only(top: 1),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.line),
          ),
          child: const Icon(
            Icons.drag_indicator_rounded,
            size: 17,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            block,
            style: const TextStyle(
              color: AppColors.slate,
              fontSize: 14,
              height: 1.35,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _TaskBoard extends StatelessWidget {
  const _TaskBoard({
    required this.tasks,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final List<BoardTask> tasks;
  final VoidCallback onAdd;
  final ValueChanged<BoardTask> onEdit;
  final ValueChanged<BoardTask> onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _SectionTitle(
                title: 'Project board',
                action: '${tasks.length} items',
              ),
            ),
            _SmallActionButton(
              icon: Icons.add_rounded,
              label: 'Task',
              onTap: onAdd,
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (tasks.isEmpty)
          _EmptyState(
            title: 'No tasks found',
            message: 'Add a task to start tracking work.',
            actionLabel: 'New task',
            onAction: onAdd,
          )
        else
          ...tasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: task.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        task.title,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    _Tag(label: task.status),
                    _ItemMenu(
                      onEdit: () => onEdit(task),
                      onDelete: () => onDelete(task),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ProfilePanel extends StatelessWidget {
  const _ProfilePanel({
    required this.pageCount,
    required this.taskCount,
    required this.onReset,
  });

  final int pageCount;
  final int taskCount;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.blueSoft,
            child: Text(
              'RA',
              style: TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('Rana Aditya', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            '$pageCount pages and $taskCount tasks in this in-memory workspace.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          _PrimaryButton(
            label: 'Reset dummy data',
            icon: Icons.refresh_rounded,
            onPressed: onReset,
          ),
        ],
      ),
    );
  }
}

class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84,
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _NavItem(
            icon: Icons.home_filled,
            label: 'Home',
            selected: selectedIndex == 0,
            onTap: () => onSelected(0),
          ),
          _NavItem(
            icon: Icons.folder_copy_outlined,
            label: 'Pages',
            selected: selectedIndex == 1,
            onTap: () => onSelected(1),
          ),
          _NavItem(
            icon: Icons.checklist_rounded,
            label: 'Tasks',
            selected: selectedIndex == 2,
            onTap: () => onSelected(2),
          ),
          _NavItem(
            icon: Icons.person_outline_rounded,
            label: 'Me',
            selected: selectedIndex == 3,
            onTap: () => onSelected(3),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.ink : AppColors.muted,
              size: 23,
            ),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? AppColors.ink : AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormSheet extends StatelessWidget {
  const _FormSheet({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          18,
          12,
          18,
          MediaQuery.viewInsetsOf(context).bottom + 18,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 14),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _TextInput extends StatelessWidget {
  const _TextInput({
    required this.controller,
    required this.label,
    this.maxLines = 1,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final int maxLines;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        validator: validator,
        maxLines: maxLines,
        decoration: _fieldDecoration(label),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 19),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.ink,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}

class _SmallActionButton extends StatelessWidget {
  const _SmallActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 17),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemMenu extends StatelessWidget {
  const _ItemMenu({required this.onEdit, required this.onDelete});

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      color: Colors.white,
      icon: const Icon(Icons.more_vert_rounded, color: AppColors.muted),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      onSelected: (value) {
        if (value == 'edit') {
          onEdit();
        } else if (value == 'delete') {
          onDelete();
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'edit', child: Text('Edit')),
        PopupMenuItem(value: 'delete', child: Text('Delete')),
      ],
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Ink(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.line),
        ),
        child: Icon(icon, size: 20, color: AppColors.ink),
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.slate),
          const SizedBox(width: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.slate,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 82,
      height: 32,
      child: Stack(
        children: List.generate(4, (index) {
          final colors = [
            AppColors.blueSoft,
            AppColors.greenSoft,
            AppColors.pinkSoft,
            AppColors.yellowSoft,
          ];

          return Positioned(
            left: index * 16,
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors[index],
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text(
                index == 3 ? '+${count - 3}' : demoInitials[index],
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.slate,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 14),
          _SmallActionButton(
            icon: Icons.add_rounded,
            label: actionLabel,
            onTap: onAction,
          ),
        ],
      ),
    );
  }
}

class WorkspacePage {
  const WorkspacePage({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.updated,
    required this.heading,
    required this.body,
    required this.blocks,
    required this.tags,
    required this.icon,
    required this.tint,
  });

  final String id;
  final String title;
  final String subtitle;
  final String updated;
  final String heading;
  final String body;
  final List<String> blocks;
  final List<String> tags;
  final IconData icon;
  final Color tint;

  WorkspacePage copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? updated,
    String? heading,
    String? body,
    List<String>? blocks,
    List<String>? tags,
    IconData? icon,
    Color? tint,
  }) {
    return WorkspacePage(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      updated: updated ?? this.updated,
      heading: heading ?? this.heading,
      body: body ?? this.body,
      blocks: blocks ?? this.blocks,
      tags: tags ?? this.tags,
      icon: icon ?? this.icon,
      tint: tint ?? this.tint,
    );
  }
}

class QuickAction {
  const QuickAction({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}

class BoardTask {
  const BoardTask({
    required this.id,
    required this.title,
    required this.status,
    required this.color,
  });

  final String id;
  final String title;
  final String status;
  final Color color;

  BoardTask copyWith({
    String? id,
    String? title,
    String? status,
    Color? color,
  }) {
    return BoardTask(
      id: id ?? this.id,
      title: title ?? this.title,
      status: status ?? this.status,
      color: color ?? this.color,
    );
  }
}

abstract final class AppColors {
  static const ink = Color(0xFF191711);
  static const slate = Color(0xFF4F4A43);
  static const muted = Color(0xFF8A8378);
  static const canvas = Color(0xFFFAF9F6);
  static const surface = Color(0xFFF3F1EC);
  static const cream = Color(0xFFFFFBF0);
  static const line = Color(0xFFE6E1D8);
  static const blueSoft = Color(0xFFDCEAFB);
  static const greenSoft = Color(0xFFDDF1E6);
  static const pinkSoft = Color(0xFFF4DDE5);
  static const yellowSoft = Color(0xFFF5E7B7);
  static const coral = Color(0xFFDF765C);
  static const teal = Color(0xFF3A8F84);
}

InputDecoration _fieldDecoration(String label) {
  return InputDecoration(
    labelText: label,
    filled: true,
    fillColor: AppColors.surface,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.ink, width: 1.2),
    ),
  );
}

String? _required(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Required';
  }
  return null;
}

String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

List<String> _splitTags(String value) {
  final tags = value
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();
  return tags.isEmpty ? ['Draft'] : tags;
}

List<String> _splitLines(String value) {
  final lines = value
      .split('\n')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();
  return lines.isEmpty ? ['Empty block'] : lines;
}

const demoInitials = ['RA', 'DS', 'MI', ''];
const taskStatuses = ['Todo', 'Doing', 'Review', 'Done'];
const pageIcons = [
  Icons.rocket_launch_outlined,
  Icons.brush_outlined,
  Icons.groups_2_outlined,
  Icons.article_outlined,
  Icons.lightbulb_outline_rounded,
];
const pageTints = [
  AppColors.blueSoft,
  AppColors.pinkSoft,
  AppColors.greenSoft,
  AppColors.yellowSoft,
];
const taskColors = [
  AppColors.teal,
  AppColors.coral,
  AppColors.ink,
  AppColors.muted,
];

const quickActions = [
  QuickAction(
    label: 'New page',
    icon: Icons.note_add_outlined,
    color: AppColors.ink,
  ),
  QuickAction(
    label: 'Tasks',
    icon: Icons.table_chart_outlined,
    color: AppColors.teal,
  ),
  QuickAction(
    label: 'Template',
    icon: Icons.dashboard_customize_outlined,
    color: AppColors.coral,
  ),
  QuickAction(
    label: 'Calendar',
    icon: Icons.calendar_month_outlined,
    color: AppColors.ink,
  ),
];

const pageTemplate = WorkspacePage(
  id: 'template-mobile-spec',
  title: 'Mobile feature spec',
  subtitle: 'Scope, user story, and acceptance criteria',
  updated: 'Now',
  heading: 'Feature specification',
  body: 'Use this template to define a mobile feature before implementation.',
  blocks: [
    'Problem: what user pain are we solving?',
    'Scope: list what is included and excluded.',
    'Acceptance criteria: define what must be true before release.',
  ],
  tags: ['Template', 'Spec', 'Draft'],
  icon: Icons.dashboard_customize_outlined,
  tint: AppColors.yellowSoft,
);

const seedPages = [
  WorkspacePage(
    id: 'launch-plan-q3',
    title: 'Launch plan Q3',
    subtitle: 'Roadmap, milestone, launch checklist',
    updated: '2m ago',
    heading: 'Mobile app launch',
    body:
        'A shared plan for product, design, and marketing to align before the public beta release.',
    blocks: [
      'Finalize onboarding copy and empty states for first-time users.',
      'Review analytics events for sign up, workspace invite, and first page creation.',
      'Prepare beta feedback database with priority, owner, and release tags.',
    ],
    tags: ['Product', 'Q3', 'High priority'],
    icon: Icons.rocket_launch_outlined,
    tint: AppColors.blueSoft,
  ),
  WorkspacePage(
    id: 'design-system-notes',
    title: 'Design system notes',
    subtitle: 'Components, tokens, mobile patterns',
    updated: '18m ago',
    heading: 'Interface foundations',
    body:
        'Core decisions for spacing, text scale, cards, tabs, and interaction states across the mobile product.',
    blocks: [
      'Keep page cards compact so users can scan many documents quickly.',
      'Use clear icons for common actions and avoid explanatory UI text.',
      'Reserve large typography for active documents and dashboard summaries.',
    ],
    tags: ['Design', 'Components', 'Mobile'],
    icon: Icons.brush_outlined,
    tint: AppColors.pinkSoft,
  ),
  WorkspacePage(
    id: 'weekly-team-sync',
    title: 'Weekly team sync',
    subtitle: 'Agenda, decisions, blockers',
    updated: '1h ago',
    heading: 'Monday sync agenda',
    body:
        'A lightweight meeting page for tracking decisions, follow-ups, and blockers without losing context.',
    blocks: [
      'Check engineering progress on offline page drafts.',
      'Confirm support plan for invite-only beta workspaces.',
      'Assign owners for launch assets and release notes.',
    ],
    tags: ['Meeting', 'Team', 'Ops'],
    icon: Icons.groups_2_outlined,
    tint: AppColors.greenSoft,
  ),
];

const seedTasks = [
  BoardTask(
    id: 'task-editor-toolbar',
    title: 'Polish mobile editor toolbar',
    status: 'Doing',
    color: AppColors.teal,
  ),
  BoardTask(
    id: 'task-onboarding-copy',
    title: 'Write onboarding template copy',
    status: 'Review',
    color: AppColors.coral,
  ),
  BoardTask(
    id: 'task-beta-demo',
    title: 'Prepare beta workspace demo',
    status: 'Todo',
    color: AppColors.ink,
  ),
];
