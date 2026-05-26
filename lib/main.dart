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
  int selectedPage = 0;
  int selectedTab = 0;

  WorkspacePage get page => demoPages[selectedPage];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _TopBar(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 106),
                children: [
                  _WorkspaceHeader(pageCount: demoPages.length, memberCount: 6),
                  const SizedBox(height: 16),
                  const _SearchField(),
                  const SizedBox(height: 16),
                  _QuickActions(
                    actions: demoActions,
                    selectedIndex: selectedTab,
                    onSelected: (index) => setState(() => selectedTab = index),
                  ),
                  const SizedBox(height: 20),
                  _SectionTitle(
                    title: selectedTab == 0 ? 'Recent pages' : 'Team spaces',
                    action: 'View all',
                  ),
                  const SizedBox(height: 10),
                  ...demoPages.indexed.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _PageTile(
                        page: entry.$2,
                        isSelected: selectedPage == entry.$1,
                        onTap: () => setState(() => selectedPage = entry.$1),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _EditorPreview(page: page),
                  const SizedBox(height: 18),
                  const _TaskBoard(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        elevation: 0,
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded),
      ),
      bottomNavigationBar: const _BottomNavigation(),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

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
          _IconButton(icon: Icons.notifications_none_rounded, onTap: () {}),
          const SizedBox(width: 8),
          _IconButton(icon: Icons.more_horiz_rounded, onTap: () {}),
        ],
      ),
    );
  }
}

class _WorkspaceHeader extends StatelessWidget {
  const _WorkspaceHeader({required this.pageCount, required this.memberCount});

  final int pageCount;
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
            '$pageCount pages updated, 4 comments waiting, and 2 docs ready for review.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              _MetricPill(icon: Icons.description_outlined, value: '24 docs'),
              SizedBox(width: 8),
              _MetricPill(icon: Icons.check_circle_outline, value: '8 tasks'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: const Row(
        children: [
          Icon(Icons.search_rounded, size: 21, color: AppColors.muted),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Search pages, tasks, notes...',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Icon(Icons.tune_rounded, size: 20, color: AppColors.slate),
        ],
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
  });

  final WorkspacePage page;
  final bool isSelected;
  final VoidCallback onTap;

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
            const SizedBox(width: 10),
            Text(
              page.updated,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditorPreview extends StatelessWidget {
  const _EditorPreview({required this.page});

  final WorkspacePage page;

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
              _IconButton(icon: Icons.ios_share_rounded, onTap: () {}),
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
  const _TaskBoard();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          title: 'Project board',
          action: '${demoTasks.length} items',
        ),
        const SizedBox(height: 10),
        ...demoTasks.map(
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
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation();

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
        children: const [
          _NavItem(icon: Icons.home_filled, label: 'Home', selected: true),
          _NavItem(icon: Icons.folder_copy_outlined, label: 'Pages'),
          _NavItem(icon: Icons.checklist_rounded, label: 'Tasks'),
          _NavItem(icon: Icons.person_outline_rounded, label: 'Me'),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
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

class WorkspacePage {
  const WorkspacePage({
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

  final String title;
  final String subtitle;
  final String updated;
  final String heading;
  final String body;
  final List<String> blocks;
  final List<String> tags;
  final IconData icon;
  final Color tint;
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
    required this.title,
    required this.status,
    required this.color,
  });

  final String title;
  final String status;
  final Color color;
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

const demoInitials = ['RA', 'DS', 'MI', ''];

const demoActions = [
  QuickAction(
    label: 'New page',
    icon: Icons.note_add_outlined,
    color: AppColors.ink,
  ),
  QuickAction(
    label: 'Database',
    icon: Icons.table_chart_outlined,
    color: AppColors.teal,
  ),
  QuickAction(
    label: 'Templates',
    icon: Icons.dashboard_customize_outlined,
    color: AppColors.coral,
  ),
  QuickAction(
    label: 'Calendar',
    icon: Icons.calendar_month_outlined,
    color: AppColors.ink,
  ),
];

const demoPages = [
  WorkspacePage(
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

const demoTasks = [
  BoardTask(
    title: 'Polish mobile editor toolbar',
    status: 'Doing',
    color: AppColors.teal,
  ),
  BoardTask(
    title: 'Write onboarding template copy',
    status: 'Review',
    color: AppColors.coral,
  ),
  BoardTask(
    title: 'Prepare beta workspace demo',
    status: 'Todo',
    color: AppColors.ink,
  ),
];
