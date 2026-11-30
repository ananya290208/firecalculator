import 'package:flutter/material.dart';
import '../../models/habit_models.dart';
import '../../models/user_model.dart';
import '../../services/habit_service.dart';
import '../../theme/app_theme.dart';

class TeamsChallengesView extends StatefulWidget {
  final HabitService habitService;

  const TeamsChallengesView({super.key, required this.habitService});

  @override
  State<TeamsChallengesView> createState() => _TeamsChallengesViewState();
}

class _TeamsChallengesViewState extends State<TeamsChallengesView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tab Header
        Container(
          color: Colors.white,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: TabBar(
                controller: _tabController,
                labelColor: const Color(0xFF16A34A),
                unselectedLabelColor: AppTheme.textMuted,
                indicatorColor: const Color(0xFF16A34A),
                indicatorWeight: 3,
                labelStyle:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                tabs: const [
                  Tab(
                    icon: Icon(Icons.forum_outlined, size: 18),
                    text: 'Accountability Feed',
                  ),
                  Tab(
                    icon: Icon(Icons.groups_outlined, size: 18),
                    text: 'Teams',
                  ),
                  Tab(
                    icon: Icon(Icons.military_tech_outlined, size: 18),
                    text: 'Shared Challenges',
                  ),
                ],
              ),
            ),
          ),
        ),

        // Tab Content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildFeedTab(),
              _buildTeamsTab(),
              _buildChallengesTab(),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Accountability Feed Tab
  // ---------------------------------------------------------------------------
  Widget _buildFeedTab() {
    final service = widget.habitService;
    final checkIns = service.teamCheckIns;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Prompt to Share
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: const Color(0xFFDCFCE7),
                      child: Text(
                        service.currentUser.avatarInitials,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Share a milestone or encouragement with your team...',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _showPostCheckInDialog,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.edit_note_rounded, size: 16),
                      label: const Text(
                        'Post Note',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Stream of Check-Ins
              if (checkIns.isEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(36),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.forum_outlined,
                          size: 42, color: Color(0xFF94A3B8)),
                      const SizedBox(height: 12),
                      const Text(
                        'No Team Activity Yet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Check in your daily habits or post a note to inspire your squad!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _showPostCheckInDialog,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                        ),
                        icon: const Icon(Icons.add_comment_rounded, size: 16),
                        label: const Text('Post First Note'),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                ...checkIns.map((ci) => _buildCheckInFeedCard(ci, service)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckInFeedCard(TeamCheckIn ci, HabitService service) {
    final bool hasHighFived =
        ci.highFives.contains(service.currentUser.name);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFFF1F5F9),
                child: Text(
                  ci.userName.isNotEmpty ? ci.userName[0] : 'U',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ci.userName,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    Text(
                      _formatFeedTime(ci.timestamp),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: ci.category.lightBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(ci.category.icon,
                        size: 11, color: ci.category.color),
                    const SizedBox(width: 4),
                    Text(
                      ci.category.title,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: ci.category.color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Text(
            ci.habitTitle,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.textDark,
            ),
          ),
          if (ci.note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              ci.note,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF334155),
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: 12),

          Row(
            children: [
              InkWell(
                onTap: () => service.toggleHighFive(ci.id),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: hasHighFived
                        ? const Color(0xFFFEF3C7)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: hasHighFived
                          ? const Color(0xFFFDE68A)
                          : AppTheme.borderLight,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🙌', style: TextStyle(fontSize: 13)),
                      const SizedBox(width: 5),
                      Text(
                        ci.highFives.isEmpty
                            ? 'High-Five'
                            : '${ci.highFives.length} High-Five${ci.highFives.length > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: hasHighFived
                              ? const Color(0xFFB45309)
                              : AppTheme.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (ci.highFives.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    ci.highFives.join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. Teams Tab
  // ---------------------------------------------------------------------------
  Widget _buildTeamsTab() {
    final service = widget.habitService;
    final teams = service.teams;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Accountability Teams',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryNavy,
                          ),
                        ),
                        Text(
                          'Share quiet daily progress with trusted peers.',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: _showJoinTeamDialog,
                        icon: const Icon(Icons.key_rounded, size: 16),
                        label: const Text('Join by Code'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: _showCreateTeamDialog,
                        icon: const Icon(Icons.group_add_rounded, size: 16),
                        label: const Text('Create Team'),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              if (teams.isEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.groups_outlined,
                          size: 48, color: Color(0xFF16A34A)),
                      const SizedBox(height: 14),
                      const Text(
                        'No Teams Created Yet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Form an accountability team with friends, family, or colleagues.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: _showCreateTeamDialog,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                        ),
                        icon: const Icon(Icons.group_add_rounded, size: 16),
                        label: const Text('Create Your First Team'),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                ...teams.map((t) => _buildTeamCard(t, service)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeamCard(Team team, HabitService service) {
    final bool isMember = team.memberIds.contains(service.activeUserId);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMember ? const Color(0xFFBBF7D0) : AppTheme.borderLight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.groups_rounded,
                  color: Color(0xFF16A34A),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Focus: ${team.focusArea} • ${team.memberIds.length} member${team.memberIds.length > 1 ? 's' : ''}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (isMember) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Joined',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF15803D),
                    ),
                  ),
                ),
              ] else ...[
                FilledButton(
                  onPressed: () {
                    service.joinTeamByCode(team.inviteCode);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Join Team'),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            team.description,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF475569),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.key_rounded,
                        size: 13, color: AppTheme.textMuted),
                    const SizedBox(width: 6),
                    Text(
                      'Invite Code: ${team.inviteCode}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'monospace',
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. Shared Challenges Tab
  // ---------------------------------------------------------------------------
  Widget _buildChallengesTab() {
    final service = widget.habitService;
    final challenges = service.challenges;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Shared Habit Challenges',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryNavy,
                          ),
                        ),
                        Text(
                          'Group challenges with registered platform members.',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _showCreateChallengeDialog,
                    icon: const Icon(Icons.add_task_rounded, size: 16),
                    label: const Text('Create Group Challenge'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              if (challenges.isEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.military_tech_outlined,
                          size: 48, color: Color(0xFF16A34A)),
                      const SizedBox(height: 14),
                      const Text(
                        'No Group Challenges Yet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Create a 30-day challenge and select registered platform users to participate together!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: _showCreateChallengeDialog,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                        ),
                        icon: const Icon(Icons.add_task_rounded, size: 16),
                        label: const Text('Create First Challenge'),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                ...challenges.map((ch) => _buildChallengeCard(ch, service)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChallengeCard(HabitChallenge ch, HabitService service) {
    final bool isParticipant =
        ch.participantIds.contains(service.activeUserId);
    final double myProgress =
        ch.participantProgress[service.activeUserId] ?? 0.0;
    final double progressPct = (myProgress / ch.targetMetric).clamp(0.0, 1.0);
    final allPlatformUsers = service.authService?.allUsers ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: ch.category.lightBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(ch.category.icon,
                    size: 20, color: ch.category.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ch.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Target: ${ch.targetMetric.toStringAsFixed(0)} ${ch.metricUnit} • ${ch.participantIds.length} Participants',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (isParticipant) ...[
                OutlinedButton.icon(
                  onPressed: () => _showLogChallengeProgressDialog(ch),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('+ Log Progress'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF16A34A),
                    side: const BorderSide(color: Color(0xFF16A34A)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ] else ...[
                FilledButton(
                  onPressed: () => service.joinChallenge(ch.id),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Join Challenge'),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),

          if (ch.description.isNotEmpty) ...[
            Text(
              ch.description,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF475569),
                height: 1.35,
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Active User Progress Bar
          if (isParticipant) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Progress: ${myProgress.toStringAsFixed(1)} / ${ch.targetMetric.toStringAsFixed(0)} ${ch.metricUnit}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
                Text(
                  '${(progressPct * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF16A34A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progressPct,
                minHeight: 8,
                backgroundColor: const Color(0xFFF1F5F9),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF16A34A),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Leaderboard of Real Platform Participants
          const Text(
            'PARTICIPANT LEADERBOARD',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppTheme.textMuted,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: ch.participantIds.map((pId) {
              final user = allPlatformUsers.firstWhere(
                (u) => u.id == pId,
                orElse: () => AppUser(
                  id: pId,
                  name: pId == service.activeUserId ? service.currentUser.name : 'Member',
                  email: '',
                  avatarInitials: pId == service.activeUserId ? service.currentUser.avatarInitials : 'M',
                  registeredAt: DateTime.now(),
                ),
              );
              final progress = ch.participantProgress[pId] ?? 0.0;
              final pct =
                  ((progress / ch.targetMetric) * 100).round().clamp(0, 100);

              final bool isMe = pId == service.activeUserId;

              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isMe ? const Color(0xFFF0FDF4) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isMe ? const Color(0xFFBBF7D0) : AppTheme.borderLight,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 10,
                      backgroundColor:
                          isMe ? const Color(0xFF16A34A) : const Color(0xFFE2E8F0),
                      child: Text(
                        user.avatarInitials,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: isMe ? Colors.white : AppTheme.textDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${user.name}${isMe ? ' (You)' : ''}: ${progress.toStringAsFixed(1)} ${ch.metricUnit} ($pct%)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isMe ? FontWeight.w800 : FontWeight.w600,
                        color: isMe ? const Color(0xFF15803D) : AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Dialogs
  // ---------------------------------------------------------------------------
  void _showCreateChallengeDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final metricCtrl = TextEditingController(text: '30');
    final unitCtrl = TextEditingController(text: 'Days');
    HabitCategory selectedCategory = HabitCategory.yoga;

    final allPlatformUsers = widget.habitService.authService?.allUsers ?? [];
    final activeId = widget.habitService.activeUserId;

    // Track selected participant IDs (active user pre-selected)
    final selectedParticipants = <String>{activeId};

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.military_tech_rounded, color: Color(0xFF16A34A)),
              SizedBox(width: 8),
              Text('Create Group Challenge',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Challenge Title:',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      hintText: 'e.g. 30-Day Yoga Streak, 100km Run/Walk',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 12),

                  const Text('Category:',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: HabitCategory.values.map((cat) {
                      final isSel = selectedCategory == cat;
                      return ChoiceChip(
                        selected: isSel,
                        label: Text(cat.title, style: const TextStyle(fontSize: 11)),
                        selectedColor: cat.color,
                        labelStyle: TextStyle(
                          color: isSel ? Colors.white : AppTheme.textDark,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (val) {
                          if (val) {
                            setDialogState(() {
                              selectedCategory = cat;
                              unitCtrl.text = cat.defaultUnit;
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Target Metric:',
                                style: TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            TextField(
                              controller: metricCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: '30',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Unit:',
                                style: TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            TextField(
                              controller: unitCtrl,
                              decoration: InputDecoration(
                                hintText: 'Days / km / pages',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  const Text('Description:',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: descCtrl,
                    decoration: InputDecoration(
                      hintText: 'Purpose and rules of this challenge...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Platform Users Selection Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'INVITE PLATFORM USERS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textMuted,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        '${selectedParticipants.length} selected',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (allPlatformUsers.isEmpty) ...[
                    const Text('No other registered users yet.',
                        style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.borderLight),
                      ),
                      child: Column(
                        children: allPlatformUsers.map((user) {
                          final isMe = user.id == activeId;
                          final isChecked =
                              selectedParticipants.contains(user.id);

                          return CheckboxListTile(
                            value: isChecked,
                            onChanged: isMe
                                ? null // creator must stay included
                                : (bool? val) {
                                    setDialogState(() {
                                      if (val == true) {
                                        selectedParticipants.add(user.id);
                                      } else {
                                        selectedParticipants.remove(user.id);
                                      }
                                    });
                                  },
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              '${user.name}${isMe ? ' (You - Creator)' : ''}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isMe
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              user.email,
                              style: const TextStyle(
                                  fontSize: 11, color: AppTheme.textMuted),
                            ),
                            secondary: CircleAvatar(
                              radius: 12,
                              backgroundColor: isChecked
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFFCBD5E1),
                              child: Text(
                                user.avatarInitials,
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: () {
                final title = titleCtrl.text.trim();
                if (title.isEmpty) return;

                final target = double.tryParse(metricCtrl.text.trim()) ?? 30.0;
                final unit = unitCtrl.text.trim().isNotEmpty
                    ? unitCtrl.text.trim()
                    : 'Days';

                widget.habitService.createGroupChallenge(
                  title: title,
                  description: descCtrl.text.trim(),
                  category: selectedCategory,
                  targetMetric: target,
                  metricUnit: unit,
                  startDate: DateTime.now(),
                  endDate: DateTime.now().add(const Duration(days: 30)),
                  participantIds: selectedParticipants.toList(),
                );
                Navigator.pop(ctx);
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
              ),
              icon: const Icon(Icons.check_rounded, size: 16),
              label: const Text('Create Challenge'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateTeamDialog() {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String focusArea = 'All Habits';
    final allPlatformUsers = widget.habitService.authService?.allUsers ?? [];
    final activeId = widget.habitService.activeUserId;
    final selectedMembers = <String>{activeId};

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: const Text('Create New Team',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Team Name:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    hintText: 'e.g. 6AM Runners, Mindful Readers',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Description:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                TextField(
                  controller: descCtrl,
                  decoration: InputDecoration(
                    hintText: 'Purpose of this accountability squad...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'INVITE PLATFORM MEMBERS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textMuted,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                ...allPlatformUsers.map((user) {
                  final isMe = user.id == activeId;
                  final isChecked = selectedMembers.contains(user.id);
                  return CheckboxListTile(
                    value: isChecked,
                    onChanged: isMe
                        ? null
                        : (val) {
                            setDialogState(() {
                              if (val == true) {
                                selectedMembers.add(user.id);
                              } else {
                                selectedMembers.remove(user.id);
                              }
                            });
                          },
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${user.name}${isMe ? ' (You)' : ''}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  );
                }),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isNotEmpty) {
                  widget.habitService.createTeam(
                    name: nameCtrl.text.trim(),
                    description: descCtrl.text.trim(),
                    focusArea: focusArea,
                    initialMemberIds: selectedMembers.toList(),
                  );
                  Navigator.pop(ctx);
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
              ),
              child: const Text('Create Team'),
            ),
          ],
        ),
      ),
    );
  }

  void _showJoinTeamDialog() {
    final codeCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Join Team by Code',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter the invite code shared by your team:',
              style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: codeCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                hintText: 'e.g. SUNRISE25, ZENFIT',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final ok =
                  widget.habitService.joinTeamByCode(codeCtrl.text.trim());
              Navigator.pop(ctx);
              if (!ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Invalid invite code. Please check again.'),
                  ),
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
            ),
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  void _showPostCheckInDialog() {
    final habitCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    HabitCategory selectedCategory = HabitCategory.run;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          title: const Text('Post Accountability Note',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Habit Title:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: habitCtrl,
                decoration: InputDecoration(
                  hintText: 'e.g. 5km Run, 30 Pages Reading, Yoga Flow',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Note / Reflection:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(
                controller: noteCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Share a brief thought, learning, or metric...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final myTeams = widget.habitService.teams
                    .where((t) =>
                        t.memberIds.contains(widget.habitService.activeUserId))
                    .toList();
                final teamId =
                    myTeams.isNotEmpty ? myTeams.first.id : 'team_general';

                widget.habitService.postCustomTeamCheckIn(
                  teamId: teamId,
                  habitTitle: habitCtrl.text.trim().isNotEmpty
                      ? habitCtrl.text.trim()
                      : 'Daily Consistency',
                  category: selectedCategory,
                  note: noteCtrl.text.trim(),
                );
                Navigator.pop(ctx);
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
              ),
              child: const Text('Post to Teams'),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogChallengeProgressDialog(HabitChallenge ch) {
    final deltaCtrl = TextEditingController(text: '1.0');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text('Log Progress for "${ch.title}"',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add to your progress (${ch.metricUnit}):',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            TextField(
              controller: deltaCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                hintText: 'e.g. 5 or 1',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final val = double.tryParse(deltaCtrl.text.trim()) ?? 1.0;
              widget.habitService.logChallengeProgress(ch.id, val);
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
            ),
            child: const Text('Update Progress'),
          ),
        ],
      ),
    );
  }

  String _formatFeedTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${diff.inDays}d ago';
    }
  }
}
