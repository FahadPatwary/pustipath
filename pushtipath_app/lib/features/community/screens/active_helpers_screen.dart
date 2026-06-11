import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:pushtipath_app/core/constants/app_colors.dart';
import 'package:pushtipath_app/models/helper_location.dart';
import 'package:pushtipath_app/services/location_service.dart';
import 'package:url_launcher/url_launcher.dart';

class ActiveHelpersScreen extends StatefulWidget {
  const ActiveHelpersScreen({super.key});

  @override
  State<ActiveHelpersScreen> createState() => _ActiveHelpersScreenState();
}

class _ActiveHelpersScreenState extends State<ActiveHelpersScreen> {
  late GoogleMapController _mapController;
  bool _showMap = true;
  String _selectedRole = 'সব';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LocationService>().getCurrentLocation();
    });
  }

  Set<Marker> _buildMarkers(List<HelperLocation> helpers) {
    final Set<Marker> markers = {};

    final currentPos = context.read<LocationService>().currentPosition;
    if (currentPos != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position: LatLng(currentPos.latitude, currentPos.longitude),
          infoWindow: const InfoWindow(title: 'আপনার অবস্থান'),
          icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueBlue),
        ),
      );
    }

    for (final helper in helpers) {
      final markerHue = _getRoleMarkerHue(helper.role);
      markers.add(
        Marker(
          markerId: MarkerId(helper.id),
          position: LatLng(helper.latitude, helper.longitude),
          infoWindow: InfoWindow(
            title: helper.name,
            snippet:
                '${helper.role.label()} • ${_formatDistance(helper.latitude, helper.longitude)}',
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(markerHue),
          onTap: () => _showHelperDetails(helper),
        ),
      );
    }

    return markers;
  }

  double _getRoleMarkerHue(HelperRole role) {
    return switch (role) {
      HelperRole.chw => BitmapDescriptor.hueGreen,
      HelperRole.volunteer => BitmapDescriptor.hueOrange,
      HelperRole.coordinator => BitmapDescriptor.hueRed,
    };
  }

  String _formatDistance(double lat, double lng) {
    final currentPos = context.read<LocationService>().currentPosition;
    if (currentPos == null) return '—';

    final distance = _calculateDistance(
      currentPos.latitude,
      currentPos.longitude,
      lat,
      lng,
    );

    if (distance < 1) {
      return '${(distance * 1000).toStringAsFixed(0)} মি';
    }
    return '${distance.toStringAsFixed(1)} কিমি';
  }

  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const p = 0.017453292519943295;
    final a = 0.5 -
        math.cos((lat2 - lat1) * p) / 2 +
        math.cos(lat1 * p) *
            math.cos(lat2 * p) *
            (1 - math.cos((lon2 - lon1) * p)) /
            2;
    return 12742 * math.asin(math.sqrt(a));
  }

  void _showHelperDetails(HelperLocation helper) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _HelperDetailsSheet(helper: helper),
    );
  }

  List<HelperLocation> _getFilteredHelpers(List<HelperLocation> helpers) {
    if (_selectedRole == 'সব') {
      return helpers;
    }

    return helpers
        .where((h) => h.role.label() == _selectedRole)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final locationService = context.watch<LocationService>();
    final currentPos = locationService.currentPosition;

    return Scaffold(
      appBar: AppBar(
        title: const Text('আপনার কাছাকাছি সাহায্যকারী'),
        backgroundColor: const Color(0xFF00A651),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.location_on,
              color: Colors.white,
            ),
            onPressed: () {
              locationService.getCurrentLocation();
              if (currentPos != null && _mapController != null) {
                _mapController.animateCamera(
                  CameraUpdate.newLatLng(
                    LatLng(currentPos.latitude, currentPos.longitude),
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: Icon(
              _showMap ? Icons.list : Icons.map,
              color: Colors.white,
            ),
            onPressed: () => setState(() => _showMap = !_showMap),
          ),
        ],
      ),
      body: locationService.isLoading && currentPos == null
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00A651)))
          : StreamBuilder<List<HelperLocation>>(
              stream: locationService.streamNearbyHelpers(),
              initialData: locationService.nearbyHelpers,
              builder: (context, snapshot) {
                final helpers = snapshot.data ?? [];
                final filteredHelpers = _getFilteredHelpers(helpers);

                if (!_showMap) {
                  return _buildListView(filteredHelpers);
                }

                return Stack(
                  children: [
                    GoogleMap(
                      onMapCreated: (controller) {
                        _mapController = controller;
                        if (currentPos != null) {
                          controller.animateCamera(
                            CameraUpdate.newLatLngZoom(
                              LatLng(currentPos.latitude, currentPos.longitude),
                              15,
                            ),
                          );
                        }
                      },
                      initialCameraPosition: CameraPosition(
                        target: currentPos != null
                            ? LatLng(currentPos.latitude, currentPos.longitude)
                            : const LatLng(23.8103, 90.3563),
                        zoom: 15,
                      ),
                      markers: _buildMarkers(filteredHelpers),
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                      zoomControlsEnabled: true,
                    ),
                    Positioned(
                      bottom: 20,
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
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${filteredHelpers.length} জন সক্রিয় সাহায্যকারী',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 32,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  _filterChip('সব', 'সব'),
                                  const SizedBox(width: 8),
                                  _filterChip('সব', 'কমিউনিটি স্বাস্থ্যকর্মী'),
                                  const SizedBox(width: 8),
                                  _filterChip('সব', 'স্বেচ্ছাসেবী'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _filterChip(String current, String label) {
    final isSelected = _selectedRole == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedRole = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00A651) : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildListView(List<HelperLocation> helpers) {
    if (helpers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'আপনার কাছাকাছি কোনো সাহায্যকারী নেই',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          color: Colors.white,
          child: SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _filterChip(_selectedRole, 'সব'),
                const SizedBox(width: 8),
                _filterChip(_selectedRole, 'কমিউনিটি স্বাস্থ্যকর্মী'),
                const SizedBox(width: 8),
                _filterChip(_selectedRole, 'স্বেচ্ছাসেবী'),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: helpers.length,
            itemBuilder: (context, index) {
              final helper = helpers[index];
              return _HelperCard(
                helper: helper,
                distance: _formatDistance(helper.latitude, helper.longitude),
                onTap: () => _showHelperDetails(helper),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HelperCard extends StatelessWidget {
  final HelperLocation helper;
  final String distance;
  final VoidCallback onTap;

  const _HelperCard({
    required this.helper,
    required this.distance,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final roleColor = _getRoleColor(helper.role);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: roleColor.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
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
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: roleColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      helper.role.emoji(),
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        helper.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.circle,
                              size: 8,
                              color: helper.isOnline
                                  ? Colors.green
                                  : Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            helper.role.label(),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: roleColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    distance,
                    style: TextStyle(
                      color: roleColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            if (helper.areaName != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.location_on,
                      size: 14, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(
                    helper.areaName!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
            if (helper.childrenServed != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.child_care,
                      size: 14, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(
                    '${helper.childrenServed} শিশুর যত্ন নিচ্ছেন',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: helper.phone != null
                        ? () =>
                            launchUrl(Uri(scheme: 'tel', path: helper.phone))
                        : null,
                    icon: const Icon(Icons.call, size: 16),
                    label: const Text('কল করুন'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: helper.phone != null
                        ? () => launchUrl(Uri(
                            scheme: 'sms',
                            path: helper.phone,
                            queryParameters: {
                              'body': 'আমাকে সাহায্য করতে পারবেন?'
                            }))
                        : null,
                    icon: const Icon(Icons.sms, size: 16),
                    label: const Text('এসএমএস'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getRoleColor(HelperRole role) {
    return switch (role) {
      HelperRole.chw => const Color(0xFF16A34A),
      HelperRole.volunteer => Colors.orange,
      HelperRole.coordinator => Colors.red,
    };
  }
}

class _HelperDetailsSheet extends StatelessWidget {
  final HelperLocation helper;

  const _HelperDetailsSheet({required this.helper});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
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
            Center(
              child: Column(
                children: [
                  Text(
                    helper.role.emoji(),
                    style: const TextStyle(fontSize: 64),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    helper.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    helper.role.label(),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (helper.areaName != null) ...[
              _infoRow(Icons.location_on, 'এলাকা', helper.areaName!),
              const SizedBox(height: 12),
            ],
            if (helper.childrenServed != null)
              _infoRow(
                Icons.child_care,
                'শিশু সেবা',
                '${helper.childrenServed} জন',
              ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: helper.phone != null
                        ? () {
                            Navigator.pop(context);
                            launchUrl(Uri(scheme: 'tel', path: helper.phone));
                          }
                        : null,
                    icon: const Icon(Icons.call),
                    label: const Text('কল করুন'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: helper.phone != null
                        ? () {
                            Navigator.pop(context);
                            launchUrl(Uri(
                              scheme: 'sms',
                              path: helper.phone,
                              queryParameters: {'body': 'আমাকে সাহায্য করতে পারবেন?'},
                            ));
                          }
                        : null,
                    icon: const Icon(Icons.message),
                    label: const Text('বার্তা'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey.shade600, size: 20),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
