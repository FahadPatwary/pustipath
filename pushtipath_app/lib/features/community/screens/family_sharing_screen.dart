import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/core/constants/app_text_styles.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/family_connection.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/community_service.dart';

class FamilySharingScreen extends StatefulWidget {
  const FamilySharingScreen({super.key});

  @override
  State<FamilySharingScreen> createState() => _FamilySharingScreenState();
}

class _FamilySharingScreenState extends State<FamilySharingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<FirebaseAuthService>().currentUser?.id;
      if (userId != null) {
        context.read<CommunityService>().fetchFamilyConnections(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final community = context.watch<CommunityService>();
    final userId = context.watch<FirebaseAuthService>().currentUser?.id;
    final connections = community.familyConnections;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(l.familyMembers),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0.5,
      ),
      body: connections.isEmpty
          ? _buildEmptyState(l)
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: connections.length,
              itemBuilder: (context, index) {
                final conn = connections[index];
                return _buildFamilyCard(context, conn, l, userId!);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMemberDialog(context, userId!),
        icon: const Icon(Icons.person_add),
        label: Text(l.addFamilyMember),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.family_restroom, size: 64, color: Colors.grey.shade300), const SizedBox(height: 16), Text(l.noData, style: const TextStyle(color: Colors.grey))]));
  }

  Widget _buildFamilyCard(BuildContext context, FamilyConnection conn, AppLocalizations l, String userId) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12), 
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [Row(children: [CircleAvatar(backgroundColor: AppColors.primary50, child: Icon(Icons.person, color: AppColors.primary)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(conn.familyMemberId, style: const TextStyle(fontWeight: FontWeight.bold)), Text(conn.relationship.name.toUpperCase(), style: TextStyle(color: Colors.grey.shade600, fontSize: 12))])), Switch(value: conn.canViewData, onChanged: (val) { context.read<CommunityService>().updateFamilyMemberPermission(connectionId: conn.id, canViewData: val, motherId: userId); })]), if (conn.canViewData) const Padding(padding: EdgeInsets.only(top: 8), child: Row(children: [Icon(Icons.visibility, size: 14, color: Colors.green), SizedBox(width: 4), Text('ডেটা দেখতে পারবেন', style: TextStyle(fontSize: 12, color: Colors.green))]))])),
    );
  }

  void _showAddMemberDialog(BuildContext context, String motherId) {
    final idCtrl = TextEditingController();
    FamilyRelationship rel = FamilyRelationship.husband;
    showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('সদস্য যোগ করুন'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: idCtrl, decoration: const InputDecoration(labelText: 'সদস্যের ইউজার আইডি')), const SizedBox(height: 12), DropdownButtonFormField<FamilyRelationship>(value: rel, items: FamilyRelationship.values.map((r) => DropdownMenuItem(value: r, child: Text(r.name.toUpperCase()))).toList(), onChanged: (v) => rel = v!, decoration: const InputDecoration(labelText: 'সম্পর্ক'))]), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')), ElevatedButton(onPressed: () { context.read<CommunityService>().addFamilyMember(motherId: motherId, familyMemberId: idCtrl.text, relationship: rel); Navigator.pop(ctx); }, child: const Text('যোগ করুন'))]));
  }
}
