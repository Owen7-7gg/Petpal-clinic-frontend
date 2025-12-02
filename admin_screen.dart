import 'package:flutter/material.dart';

import 'api_service.dart';
import 'models/user.dart';
import 'models/pet.dart';
import 'models/service.dart';
import 'models/appointment.dart';
import 'models/medical_record.dart';

const _bgColor = Color(0xFFF4F6FB);
const _primaryBlue = Color(0xFF327DFF);
const _purple = Color(0xFF7C3AED);
const _yellow = Color(0xFFFFB020);

// ---------------- ADMIN HOME (RESPONSIVE) ----------------

class AdminHomeScreen extends StatefulWidget {
  final AppUser user;
  final VoidCallback onLogout;

  const AdminHomeScreen({
    super.key,
    required this.user,
    required this.onLogout,
  });

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _index = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final screens = [
      const AdminAppointmentsScreen(),
      const AdminPetsScreen(),
      const AdminUsersScreen(),
      const AdminRecordsByServiceScreen(),
    ];

    // Detect screen size
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 768; // PC / tablet
    final bool isMobile = screenWidth < 768; // Phone

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: _bgColor,
      // On mobile, show drawer (hidden side menu)
      drawer: isMobile ? _buildDrawer() : null,
      body: Row(
        children: [
          // On desktop, show static sidebar
          if (isDesktop)
            Container(
              width: 220,
              color: Colors.white,
              child: _buildSidebarContent(),
            ),

          // Main content
          Expanded(
            child: Column(
              children: [
                // TOP BAR
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      // 3-dot menu button on mobile
                      if (isMobile)
                        IconButton(
                          icon: const Icon(Icons.more_vert, size: 28),
                          onPressed: () {
                            _scaffoldKey.currentState?.openDrawer();
                          },
                        ),
                      if (isMobile) const SizedBox(width: 8),

                      // Title + welcome
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getScreenTitle(_index),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Welcome, ${widget.user.name}!',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Logout icon on desktop (for quick access)
                      if (isDesktop)
                        IconButton(
                          onPressed: widget.onLogout,
                          icon: const Icon(Icons.logout, color: Colors.black54),
                        ),
                    ],
                  ),
                ),

                // CONTENT
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(isMobile ? 16 : 24),
                    child: screens[_index],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getScreenTitle(int index) {
    switch (index) {
      case 0:
        return 'Dashboard';
      case 1:
        return 'Pets';
      case 2:
        return 'Users';
      case 3:
        return 'Medical Records';
      default:
        return 'Dashboard';
    }
  }

  // Drawer for mobile (same menu as sidebar)
  Widget _buildDrawer() {
    return Drawer(
      child: Container(color: Colors.white, child: _buildSidebarContent()),
    );
  }

  // Shared sidebar content (used by desktop sidebar + mobile drawer)
  Widget _buildSidebarContent() {
    final bool isMobile = MediaQuery.of(context).size.width < 768;

    return Column(
      children: [
        const SizedBox(height: 24),

        // Logo / title
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.home_filled, size: 32, color: _primaryBlue),
            SizedBox(width: 8),
            Text(
              'Pet Clinic\nAdmin',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),

        const SizedBox(height: 32),

        // NAV ITEMS (equal “box bar” style)
        _SideNavItem(
          icon: Icons.dashboard_outlined,
          label: 'Dashboard',
          selected: _index == 0,
          onTap: () {
            setState(() => _index = 0);
            if (isMobile) Navigator.pop(context); // close drawer
          },
        ),
        _SideNavItem(
          icon: Icons.pets,
          label: 'Pets',
          selected: _index == 1,
          onTap: () {
            setState(() => _index = 1);
            if (isMobile) Navigator.pop(context);
          },
        ),
        _SideNavItem(
          icon: Icons.people_alt_outlined,
          label: 'Users',
          selected: _index == 2,
          onTap: () {
            setState(() => _index = 2);
            if (isMobile) Navigator.pop(context);
          },
        ),
        _SideNavItem(
          icon: Icons.medical_information_outlined,
          label: 'Records',
          selected: _index == 3,
          onTap: () {
            setState(() => _index = 3);
            if (isMobile) Navigator.pop(context);
          },
        ),

        const Spacer(),

        // Logout item
        _SideNavItem(
          icon: Icons.logout,
          label: 'Sign Out',
          selected: false,
          onTap: () {
            widget.onLogout();
            if (isMobile) Navigator.pop(context);
          },
        ),

        const SizedBox(height: 24),
      ],
    );
  }
}

// Sidebar item – equal box bar style
class _SideNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SideNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 48, // all boxes same height
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? _primaryBlue.withOpacity(0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected ? _primaryBlue : Colors.grey.shade700,
              size: 20,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: selected ? _primaryBlue : Colors.grey.shade800,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- ADMIN: APPOINTMENTS (DASHBOARD) ----------------

class AdminAppointmentsScreen extends StatefulWidget {
  const AdminAppointmentsScreen({super.key});

  @override
  State<AdminAppointmentsScreen> createState() =>
      _AdminAppointmentsScreenState();
}

class _AdminAppointmentsScreenState extends State<AdminAppointmentsScreen> {
  late Future<List<Appointment>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.getAllAppointments();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = ApiService.getAllAppointments();
    });
  }

  Future<void> _changeStatus(Appointment a, String status) async {
    await ApiService.updateAppointmentStatus(a.id!, status);
    _refresh();
  }

  // ---- DIALOG TO ADD MEDICAL RECORD ----
  void _openAddRecordDialog(Appointment a) {
    final doctorCtrl = TextEditingController();
    final diagnosisCtrl = TextEditingController();
    final treatmentCtrl = TextEditingController();
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Medical Record'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: doctorCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Doctor name (optional)',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: diagnosisCtrl,
                  decoration: const InputDecoration(labelText: 'Diagnosis *'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: treatmentCtrl,
                  decoration: const InputDecoration(labelText: 'Treatment *'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final doctorName = doctorCtrl.text.trim().isEmpty
                    ? null
                    : doctorCtrl.text.trim();
                final diagnosis = diagnosisCtrl.text.trim();
                final treatment = treatmentCtrl.text.trim();
                final notes = notesCtrl.text.trim().isEmpty
                    ? null
                    : notesCtrl.text.trim();

                if (diagnosis.isEmpty || treatment.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Diagnosis and treatment are required'),
                    ),
                  );
                  return;
                }

                try {
                  await ApiService.createMedicalRecord(
                    appointmentId: a.id!, // Appointment model must have id
                    doctorName: doctorName,
                    diagnosis: diagnosis,
                    treatment: treatment,
                    notes: notes,
                  );

                  if (!mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Medical record saved')),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<List<Appointment>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final list = snapshot.data ?? [];
          if (list.isEmpty) {
            return const Center(child: Text('No appointments.'));
          }

          final total = list.length;
          final approved = list
              .where((a) => a.status.toLowerCase() == 'approved')
              .length;
          final pending = list
              .where((a) => a.status.toLowerCase() == 'pending')
              .length;

          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              // Top summary cards
              Row(
                children: [
                  Expanded(
                    child: _DashboardCard(
                      title: 'Total Appointments',
                      subtitle: 'All records',
                      mainText: '$total',
                      color: _primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DashboardCard(
                      title: 'Approved',
                      subtitle: 'Ready to serve',
                      mainText: '$approved',
                      color: _purple,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DashboardCard(
                      title: 'Pending',
                      subtitle: 'Need review',
                      mainText: '$pending',
                      color: _yellow,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Text(
                'Upcoming & recent appointments',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 12),

              ...list.map(
                (a) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                        color: Colors.black.withOpacity(0.05),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.calendar_today,
                          color: _primaryBlue,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${a.serviceName ?? ''} • ${a.petName ?? ''}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Owner: ${a.ownerName ?? ''}',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Time: ${a.appointmentTime}',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                _StatusChip(text: a.status),
                                const Spacer(),
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'record') {
                                      _openAddRecordDialog(a);
                                    } else {
                                      _changeStatus(a, value);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'Approved',
                                      child: Text('Approve'),
                                    ),
                                    PopupMenuItem(
                                      value: 'Rejected',
                                      child: Text('Reject'),
                                    ),
                                    PopupMenuItem(
                                      value: 'Completed',
                                      child: Text('Mark completed'),
                                    ),
                                    PopupMenuItem(
                                      value: 'record',
                                      child: Text('Add medical record'),
                                    ),
                                  ],
                                  child: const Icon(Icons.more_horiz, size: 22),
                                ),
                              ],
                            ),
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
}

// Small card at top - FIXED FOR PHONE SCREENS
class _DashboardCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String mainText;
  final Color color;

  const _DashboardCard({
    required this.title,
    required this.subtitle,
    required this.mainText,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white70,
              ), // Reduced from 14
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              mainText,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 2), // Reduced from 4
          Flexible(
            child: Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white70,
              ), // Reduced from 12
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String text;

  const _StatusChip({required this.text});

  Color _chipColor() {
    final lower = text.toLowerCase();
    if (lower == 'approved' || lower == 'completed') {
      return Colors.green;
    } else if (lower == 'rejected') {
      return Colors.red;
    } else {
      return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _chipColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
// ---------------- ADMIN: PETS ----------------

class AdminPetsScreen extends StatelessWidget {
  const AdminPetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Pet>>(
      future: ApiService.getAllPets(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final pets = snapshot.data ?? [];
        if (pets.isEmpty) {
          return const Center(child: Text('No pets.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 24),
          itemCount: pets.length,
          itemBuilder: (context, i) {
            final p = pets[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                    color: Colors.black.withOpacity(0.05),
                  ),
                ],
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _primaryBlue.withOpacity(0.1),
                  child: const Icon(Icons.pets, color: _primaryBlue),
                ),
                title: Text(
                  p.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${p.species} (Owner ID: ${p.ownerId})',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ---------------- ADMIN: USERS ----------------

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<AppUser>>(
      future: ApiService.getAllUsers(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final users = snapshot.data ?? [];
        if (users.isEmpty) {
          return const Center(child: Text('No users.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 24),
          itemCount: users.length,
          itemBuilder: (context, i) {
            final u = users[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                    color: Colors.black.withOpacity(0.05),
                  ),
                ],
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _purple.withOpacity(0.1),
                  child: const Icon(Icons.person, color: _purple),
                ),
                title: Text(
                  u.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${u.email}\nRole: ${u.role}',
                  style: const TextStyle(fontSize: 13),
                ),
                isThreeLine: true,
              ),
            );
          },
        );
      },
    );
  }
}

// ---------------- ADMIN: RECORDS BY SERVICE ----------------

class AdminRecordsByServiceScreen extends StatefulWidget {
  const AdminRecordsByServiceScreen({super.key});

  @override
  State<AdminRecordsByServiceScreen> createState() =>
      _AdminRecordsByServiceScreenState();
}

class _AdminRecordsByServiceScreenState
    extends State<AdminRecordsByServiceScreen> {
  List<ClinicService> _services = [];
  ClinicService? _selected;
  late Future<List<MedicalRecord>> _future;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final services = await ApiService.getServices();
      setState(() {
        _services = services;
        if (services.isNotEmpty) {
          _selected = services.first;
          _future = ApiService.getRecordsByService(_selected!.id);
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _onServiceChanged(ClinicService? s) {
    setState(() {
      _selected = s;
      if (s != null) {
        _future = ApiService.getRecordsByService(s.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_services.isEmpty) {
      return const Center(child: Text('No services defined.'));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Medical records by service',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                blurRadius: 8,
                offset: const Offset(0, 3),
                color: Colors.black.withOpacity(0.05),
              ),
            ],
          ),
          child: DropdownButton<ClinicService>(
            value: _selected,
            isExpanded: true,
            underline: const SizedBox.shrink(),
            onChanged: _onServiceChanged,
            items: _services
                .map((s) => DropdownMenuItem(value: s, child: Text(s.name)))
                .toList(),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: FutureBuilder<List<MedicalRecord>>(
            future: _future,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              final records = snapshot.data ?? [];
              if (records.isEmpty) {
                return const Center(
                  child: Text('No records for this service.'),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: records.length,
                itemBuilder: (context, i) {
                  final r = records[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                          color: Colors.black.withOpacity(0.05),
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _yellow.withOpacity(0.1),
                        child: const Icon(
                          Icons.medical_information_outlined,
                          color: _yellow,
                        ),
                      ),
                      title: Text(
                        '${r.petName ?? 'Pet'} • ${r.ownerName ?? 'Owner'}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        'Diagnosis: ${r.diagnosis ?? '-'}\n'
                        'Treatment: ${r.treatment ?? '-'}',
                        style: const TextStyle(fontSize: 13),
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
