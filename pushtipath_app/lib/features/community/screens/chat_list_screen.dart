import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/models/user.dart';
import 'package:pushtipath_app/services/chat_service.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/role_permission_service.dart';

// Contact model for UI
class _Contact {
  final String id;
  final String name;
  final String role;
  final String lastMsg;
  final String time;
  final int unread;
  final bool isOnline;
  final IconData icon;
  final Color color;
  final bool isGroup;

  const _Contact({
    required this.id,
    required this.name,
    required this.role,
    required this.lastMsg,
    required this.time,
    required this.unread,
    required this.isOnline,
    required this.icon,
    required this.color,
    this.isGroup = false,
  });
}

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  List<_Contact> _contacts = [];
  bool _loading = true;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final user = context.read<FirebaseAuthService>().currentUser;
    if (user == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final isChw = user.role.toString().contains('chw');
    final raw = await context
        .read<ChatService>()
        .fetchContacts(myId: user.id, isChw: isChw);

    if (!mounted) return;

    // Filter contacts based on role permissions
    final permissionService = RolePermissionService(user: user);
    final filteredContacts = raw.where((c) {
      final recipientRole = _parseRole(c.role);
      return permissionService.canChatWith(recipientRole);
    }).toList();

    setState(() {
      _contacts = filteredContacts
          .map((c) => _Contact(
                id: c.id,
                name: c.name,
                role: _roleLabel(c.role),
                lastMsg: 'বার্তা পাঠান',
                time: '',
                unread: 0,
                isOnline: true,
                icon: _getRoleIcon(c.role),
                color: _getRoleColor(c.role),
              ))
          .toList();
      _loading = false;
    });
  }

  UserRole _parseRole(String roleStr) {
    if (roleStr.contains('chw')) return UserRole.chw;
    if (roleStr.contains('volunteer')) return UserRole.volunteer;
    return UserRole.guardian;
  }

  /// Localized display label for a role key.
  String _roleLabel(String roleKey) {
    if (roleKey.contains('chw')) return 'কমিউনিটি স্বাস্থ্যকর্মী';
    if (roleKey.contains('volunteer')) return 'স্বেচ্ছাসেবী';
    return 'অভিভাবক';
  }

  IconData _getRoleIcon(String role) {
    if (role.contains('chw')) return Icons.medical_services;
    if (role.contains('volunteer')) return Icons.volunteer_activism;
    return Icons.person;
  }

  Color _getRoleColor(String role) {
    if (role.contains('chw')) return const Color(0xFF00A651);
    if (role.contains('volunteer')) return Colors.purple;
    return Colors.blue;
  }

  List<_Contact> get _filtered {
    if (_query.isEmpty) return _contacts;
    return _contacts
        .where((c) =>
            c.name.toLowerCase().contains(_query.toLowerCase()) ||
            c.role.toLowerCase().contains(_query.toLowerCase()))
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<FirebaseAuthService>().currentUser;
    final firstName = (user?.fullName ?? 'আপনি').split(' ').first;
    final health = _filtered
        .where((c) => !c.isGroup)
        .toList();
    final groups = _filtered.where((c) => c.isGroup).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00A651),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'চ্যাট ও কল',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              'স্বাগতম, $firstName',
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            color: const Color(0xFF00A651),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'পরিচিতি খুঁজুন...',
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.search, color: Colors.grey.shade400),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),

          // Quick call buttons
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _QuickAction(
                  icon: Icons.call,
                  label: 'জরুরি কল',
                  color: Colors.red,
                  onTap: () => _showEmergencyCall(context),
                ),
                _QuickAction(
                  icon: Icons.video_call,
                  label: 'ভিডিও কল',
                  color: const Color(0xFF3B82F6),
                  onTap: () => _openFirstContact(context),
                ),
                _QuickAction(
                  icon: Icons.add_comment,
                  label: 'নতুন চ্যাট',
                  color: const Color(0xFF00A651),
                  onTap: () => _openFirstContact(context),
                ),
                _QuickAction(
                  icon: Icons.group_add,
                  label: 'গ্রুপ',
                  color: const Color(0xFFF97316),
                  onTap: () => _openFirstContact(context),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF00A651)))
                : _filtered.isEmpty
                ? _emptyState()
                : ListView(
                    children: [
                      // Health team section
                      if (health.isNotEmpty) ...[
                        _sectionHeader('আমার স্বাস্থ্যসেবা টিম',
                            Icons.health_and_safety),
                        ...health.map((c) => _ContactTile(
                              contact: c,
                              onTap: () => _openChat(context, c),
                            )),
                      ],

                      // Groups section
                      if (groups.isNotEmpty) ...[
                        _sectionHeader(
                            'গ্রুপ চ্যাট', Icons.groups_rounded),
                        ...groups.map((c) => _ContactTile(
                              contact: c,
                              onTap: () => _openChat(context, c),
                            )),
                      ],

                      const SizedBox(height: 80),
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'chat_list_fab',
        backgroundColor: const Color(0xFF00A651),
        onPressed: () => _openFirstContact(context),
        child: const Icon(Icons.edit_rounded, color: Colors.white),
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          Icon(icon, size: 15, color: Colors.grey.shade500),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade500,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            _query.isNotEmpty
                ? 'কোনো পরিচিতি পাওয়া যায়নি'
                : 'এখনও কোনো স্বাস্থ্যকর্মী নিযুক্ত করা হয়নি',
            style: TextStyle(color: Colors.grey.shade500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _openFirstContact(BuildContext context) {
    if (_contacts.isNotEmpty) {
      _openChat(context, _contacts.first);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('এখনও কোনো স্বাস্থ্যকর্মী নিযুক্ত করা হয়নি।')),
      );
    }
  }

  void _openChat(BuildContext context, _Contact c) {
    Navigator.pushNamed(
      context,
      '/chat',
      arguments: {
        'receiverId': c.id,
        'name': c.name,
        'role': c.role,
        'avatar': c.icon,
        'isOnline': c.isOnline,
        'color': c.color,
      },
    );
  }

  void _showEmergencyCall(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.emergency, color: Colors.red),
            SizedBox(width: 8),
            Text(
              'জরুরি নম্বর',
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _emergencyRow('জাতীয় জরুরি', '999'),
            _emergencyRow('অ্যাম্বুলেন্স', '199'),
            _emergencyRow('স্বাস্থ্য বাতায়ন', '16743'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('বন্ধ করুন',
                style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  Widget _emergencyRow(String label, String number) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(number,
                    style: const TextStyle(
                        color: Colors.red,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            ),
            icon: const Icon(Icons.call, color: Colors.white, size: 16),
            label: const Text('কল',
                style: TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

// ── Quick action button ────────────────────────────────────────────────────────

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Contact tile ──────────────────────────────────────────────────────────────

class _ContactTile extends StatelessWidget {
  const _ContactTile({required this.contact, required this.onTap});

  final _Contact contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            // Avatar
            Stack(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: contact.color.withValues(alpha: 0.12),
                    shape: contact.isGroup
                        ? BoxShape.rectangle
                        : BoxShape.circle,
                    borderRadius:
                        contact.isGroup ? BorderRadius.circular(14) : null,
                  ),
                  child: Icon(contact.icon, color: contact.color, size: 24),
                ),
                if (contact.isOnline)
                  Positioned(
                    bottom: 1,
                    right: 1,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00A651),
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),

            // Name + last message
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          contact.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      Text(
                        contact.time,
                        style: TextStyle(
                          fontSize: 11,
                          color: contact.unread > 0
                              ? const Color(0xFF00A651)
                              : Colors.grey.shade400,
                          fontWeight: contact.unread > 0
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          contact.lastMsg,
                          style: TextStyle(
                            fontSize: 13,
                            color: contact.unread > 0
                                ? Colors.black87
                                : Colors.grey.shade500,
                            fontWeight: contact.unread > 0
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (contact.unread > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: Color(0xFF00A651),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${contact.unread}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    contact.role,
                    style: TextStyle(
                      fontSize: 11,
                      color: contact.color.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
