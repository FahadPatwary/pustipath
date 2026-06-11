import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:pushtipath_app/l10n/app_localizations.dart';
import 'package:pushtipath_app/models/helper_location.dart';
import 'package:pushtipath_app/services/location_service.dart';
import 'package:pushtipath_app/services/firebase_auth_service.dart';
import 'package:pushtipath_app/services/role_permission_service.dart';

class CommunityHeatmapScreen extends StatefulWidget {
  const CommunityHeatmapScreen({super.key});

  @override
  State<CommunityHeatmapScreen> createState() => _CommunityHeatmapScreenState();
}

class _CommunityHeatmapScreenState extends State<CommunityHeatmapScreen> {
  String selectedFilter = 'সব';
  bool _showMap = true;
  late GoogleMapController _mapController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LocationService>().fetchAreaCoverages();
    });
  }

  Color _getRiskColor(double riskPercentage) {
    if (riskPercentage > 25) return Colors.red;
    if (riskPercentage > 10) return Colors.orange;
    return Colors.green;
  }

  Set<Circle> _buildCircles(List<AreaCoverage> areas) {
    return areas.map((area) {
      return Circle(
        circleId: CircleId(area.id),
        center: LatLng(area.latitude, area.longitude),
        radius: 500 + (area.riskPercentage * 50),
        fillColor: _getRiskColor(area.riskPercentage).withValues(alpha: 0.3),
        strokeColor: _getRiskColor(area.riskPercentage),
        strokeWidth: 2,
      );
    }).toSet();
  }

  Set<Marker> _buildAreaMarkers(List<AreaCoverage> areas) {
    return areas.map((area) {
      return Marker(
        markerId: MarkerId(area.id),
        position: LatLng(area.latitude, area.longitude),
        infoWindow: InfoWindow(
          title: area.name,
          snippet: 'ঝুঁকি: ${area.riskPercentage.toStringAsFixed(1)}%',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          _getRiskColor(area.riskPercentage) == Colors.red
              ? BitmapDescriptor.hueRed
              : _getRiskColor(area.riskPercentage) == Colors.orange
                  ? BitmapDescriptor.hueOrange
                  : BitmapDescriptor.hueGreen,
        ),
      );
    }).toSet();
  }

  List<AreaCoverage> _getFilteredAreas(List<AreaCoverage> areas) {
    if (selectedFilter == 'সব') return areas;
    return areas
        .where((area) => area.riskLevel == selectedFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final user = context.watch<FirebaseAuthService>().currentUser;
    final permissionService =
        user != null ? RolePermissionService(user: user) : null;
    final canEdit = permissionService?.canEditCommunityData() ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F6),
      appBar: AppBar(
        title: Text(
          l.communityHeatmap,
          style: GoogleFonts.hindSiliguri(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF00A651)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Only show refresh button to CHW (edit permission)
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.refresh, color: Color(0xFF00A651)),
              onPressed: () {
                context.read<LocationService>().fetchAreaCoverages();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'ডেটা আপডেট হচ্ছে...',
                      style: GoogleFonts.hindSiliguri(),
                    ),
                    backgroundColor: const Color(0xFF00A651),
                  ),
                );
              },
            ),
          IconButton(
            icon: Icon(
              _showMap ? Icons.list : Icons.map,
              color: const Color(0xFF00A651),
            ),
            onPressed: () => setState(() => _showMap = !_showMap),
          ),
        ],
      ),
      body: StreamBuilder<List<AreaCoverage>>(
        stream: context.read<LocationService>().streamAreaCoverages(),
        initialData: context.read<LocationService>().areaCoverages,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              snapshot.data == null) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00A651)),
            );
          }

          final allAreas = snapshot.data ?? [];
          final filteredAreas = _getFilteredAreas(allAreas);

          if (_showMap) {
            return _buildMapView(filteredAreas);
          } else {
            return _buildListView(filteredAreas);
          }
        },
      ),
    );
  }

  Widget _buildMapView(List<AreaCoverage> areas) {
    return Stack(
      children: [
        GoogleMap(
          onMapCreated: (controller) {
            _mapController = controller;
            if (areas.isNotEmpty) {
              _mapController.animateCamera(
                CameraUpdate.newLatLngZoom(
                  LatLng(areas[0].latitude, areas[0].longitude),
                  12,
                ),
              );
            }
          },
          initialCameraPosition: const CameraPosition(
            target: LatLng(23.8103, 90.3563),
            zoom: 12,
          ),
          markers: _buildAreaMarkers(areas),
          circles: _buildCircles(areas),
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          zoomControlsEnabled: true,
        ),
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 12,
                ),
              ],
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _filterChip('সব', 'সব'),
                  const SizedBox(width: 8),
                  _filterChip('সব', 'উচ্চ'),
                  const SizedBox(width: 8),
                  _filterChip('সব', 'মধ্যম'),
                  const SizedBox(width: 8),
                  _filterChip('সব', 'কম'),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildListView(List<AreaCoverage> areas) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ঝুঁকির মাত্রা অনুযায়ী ফিল্টার করুন',
                style: GoogleFonts.hindSiliguri(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _filterChip(selectedFilter, 'সব'),
                    const SizedBox(width: 8),
                    _filterChip(selectedFilter, 'উচ্চ'),
                    const SizedBox(width: 8),
                    _filterChip(selectedFilter, 'মধ্যম'),
                    const SizedBox(width: 8),
                    _filterChip(selectedFilter, 'কম'),
                  ],
                ),
              ),
            ],
          ),
        ),
        _buildStatisticsCard(areas),
        Expanded(
          child: areas.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.location_off,
                        size: 64,
                        color: Colors.grey.shade300,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'কোনো এলাকা পাওয়া যায়নি',
                        style: GoogleFonts.hindSiliguri(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: areas.length,
                  itemBuilder: (context, index) {
                    final area = areas[index];
                    return _buildAreaCard(area);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildStatisticsCard(List<AreaCoverage> areas) {
    int totalChildren = 0;
    int totalMalnourished = 0;
    int totalHelpers = 0;

    for (final area in areas) {
      totalChildren += area.totalChildren;
      totalMalnourished += area.malnourishedCount;
      totalHelpers += area.activeHelpers.length;
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF00A651),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard('মোট শিশু', '$totalChildren', Icons.child_care),
          ),
          Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
          Expanded(
            child: _buildStatCard('ঝুঁকিতে', '$totalMalnourished', Icons.warning),
          ),
          Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
          Expanded(
            child: _buildStatCard('সাহায্যকারী', '$totalHelpers', Icons.people),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.hindSiliguri(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          title,
          style: GoogleFonts.hindSiliguri(
            color: Colors.white.withOpacity(0.9),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildAreaCard(AreaCoverage area) {
    final riskColor = _getRiskColor(area.riskPercentage);
    final riskLabel = area.riskLevel;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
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
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: riskColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  area.name,
                  style: GoogleFonts.hindSiliguri(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: riskColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  riskLabel,
                  style: GoogleFonts.hindSiliguri(
                    color: riskColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  'মোট শিশু',
                  '${area.totalChildren}',
                  Icons.child_care,
                ),
              ),
              Expanded(
                child: _buildInfoItem(
                  'অপুষ্টিতে',
                  '${area.malnourishedCount}',
                  Icons.warning,
                ),
              ),
              Expanded(
                child: _buildInfoItem(
                  'সক্রিয়',
                  '${area.activeHelpers.length}',
                  Icons.people,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (area.activeHelpers.isNotEmpty) ...[
            Divider(color: Colors.grey.shade200),
            const SizedBox(height: 10),
            Text(
              'সক্রিয় সাহায্যকারী (${area.activeHelpers.length})',
              style: GoogleFonts.hindSiliguri(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: area.activeHelpers.map((helper) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${helper.role.emoji()} ${helper.name}',
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 11,
                      color: Colors.grey.shade700,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () => _showAreaDetails(area),
                child: Text(
                  'বিস্তারিত',
                  style: GoogleFonts.hindSiliguri(
                    color: const Color(0xFF00A651),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/volunteer_tasks'),
                icon: const Icon(Icons.assignment, size: 16),
                label: Text(
                  'কাজ দেখুন',
                  style: GoogleFonts.hindSiliguri(
                    color: const Color(0xFF00A651),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.grey.shade600, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.hindSiliguri(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.hindSiliguri(
            color: Colors.grey.shade600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _filterChip(String current, String label) {
    final isSelected = selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => selectedFilter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00A651) : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.hindSiliguri(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  void _showAreaDetails(AreaCoverage area) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '${area.name} এর বিস্তারিত',
                style: GoogleFonts.hindSiliguri(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _buildDetailRow('এলাকার নাম', area.name),
              _buildDetailRow('মোট শিশু', '${area.totalChildren} জন'),
              _buildDetailRow('অপুষ্টিতে আক্রান্ত', '${area.malnourishedCount} জন'),
              _buildDetailRow('ঝুঁকির হার', '${area.riskPercentage.toStringAsFixed(1)}%'),
              _buildDetailRow('ঝুঁকির মাত্রা', area.riskLevel),
              _buildDetailRow('সক্রিয় সাহায্যকারী', '${area.activeHelpers.length} জন'),
              if (area.activeHelpers.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'সাহায্যকারীরা',
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...area.activeHelpers.map((helper) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Text(
                          helper.role.emoji(),
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                helper.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                helper.role.label(),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/help_request_map');
                      },
                      icon: const Icon(Icons.help, color: Colors.white),
                      label: Text(
                        'সাহায্য চাই',
                        style: GoogleFonts.hindSiliguri(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/volunteer_tasks');
                      },
                      icon: const Icon(Icons.assignment, color: Colors.white),
                      label: Text(
                        'কাজ দেখুন',
                        style: GoogleFonts.hindSiliguri(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00A651),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: GoogleFonts.hindSiliguri(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.hindSiliguri(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
