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

class UserHomeScreen extends StatefulWidget {
  final AppUser user;
  final VoidCallback onLogout;

  const UserHomeScreen({super.key, required this.user, required this.onLogout});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  int _index = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final screens = [
      UserAppointmentsScreen(userId: widget.user.id),
      UserPetsScreen(userId: widget.user.id),
      UserRecordsByServiceScreen(userId: widget.user.id),
    ];

    // Detect screen width
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 768; // PC screen
    final isMobile = screenWidth < 768; // Phone screen

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: _bgColor,
      // Mobile drawer (hidden menu)
      drawer: isMobile ? _buildDrawer() : null,
      body: Row(
        children: [
          // Desktop: Show sidebar permanently
          if (isDesktop)
            Container(
              width: 220,
              color: Colors.white,
              child: _buildSidebarContent(),
            ),

          // Main content area
          Expanded(
            child: Column(
              children: [
                // Top bar with hamburger menu for mobile
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      // Hamburger menu icon (only on mobile)
                      if (isMobile)
                        IconButton(
                          icon: const Icon(Icons.menu, size: 28),
                          onPressed: () {
                            _scaffoldKey.currentState?.openDrawer();
                          },
                        ),
                      if (isMobile) const SizedBox(width: 8),

                      // Title and welcome text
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
                    ],
                  ),
                ),

                // Content area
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
        return 'Medical Records';
      default:
        return 'Dashboard';
    }
  }

  // Drawer for mobile (sliding menu)
  Widget _buildDrawer() {
    return Drawer(
      child: Container(color: Colors.white, child: _buildSidebarContent()),
    );
  }

  // Shared sidebar content for both desktop and mobile
  Widget _buildSidebarContent() {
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
              'Pet Clinic\nUser',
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

        _SideNavItem(
          icon: Icons.dashboard_outlined,
          label: 'Dashboard',
          selected: _index == 0,
          onTap: () {
            setState(() => _index = 0);
            // Close drawer on mobile after selection
            if (MediaQuery.of(context).size.width < 768) {
              Navigator.pop(context);
            }
          },
        ),
        _SideNavItem(
          icon: Icons.pets,
          label: 'Pets',
          selected: _index == 1,
          onTap: () {
            setState(() => _index = 1);
            if (MediaQuery.of(context).size.width < 768) {
              Navigator.pop(context);
            }
          },
        ),
        _SideNavItem(
          icon: Icons.medical_information_outlined,
          label: 'Records',
          selected: _index == 2,
          onTap: () {
            setState(() => _index = 2);
            if (MediaQuery.of(context).size.width < 768) {
              Navigator.pop(context);
            }
          },
        ),

        const Spacer(),

        _SideNavItem(
          icon: Icons.logout,
          label: 'Sign Out',
          selected: false,
          onTap: () {
            widget.onLogout();
            if (MediaQuery.of(context).size.width < 768) {
              Navigator.pop(context);
            }
          },
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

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
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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

/// ----- Dashboard with Appointments (User) -----

class UserAppointmentsScreen extends StatefulWidget {
  final int userId;

  const UserAppointmentsScreen({super.key, required this.userId});

  @override
  State<UserAppointmentsScreen> createState() => _UserAppointmentsScreenState();
}

class _UserAppointmentsScreenState extends State<UserAppointmentsScreen> {
  late Future<List<Appointment>> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetchUserAppointments();
  }

  Future<List<Appointment>> _fetchUserAppointments() async {
    final allAppointments = await ApiService.getAllAppointments();
    // Filter appointments for current user only
    return allAppointments.where((a) => a.userId == widget.userId).toList();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _fetchUserAppointments();
    });
  }

  Future<void> _changeStatus(Appointment a, String status) async {
    await ApiService.updateAppointmentStatus(a.id!, status);
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<List<Appointment>>(
        future: _future,
        builder: (context, snapshot) {
          // Show loading indicator while fetching
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Show error if there's an error
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final list = snapshot.data ?? [];

          // Calculate statistics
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
              // Summary cards - responsive layout (ALWAYS SHOW)
              isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: _DashboardCard(
                            title: 'Total Appointments',
                            subtitle: 'All records',
                            mainText: '$total',
                            color: _primaryBlue,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: _DashboardCard(
                            title: 'Approved',
                            subtitle: 'Ready to serve',
                            mainText: '$approved',
                            color: _purple,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: _DashboardCard(
                            title: 'Pending',
                            subtitle: 'Need review',
                            mainText: '$pending',
                            color: _yellow,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: _DashboardCard(
                            title: 'Total Appointments',
                            subtitle: 'All records',
                            mainText: '$total',
                            color: _primaryBlue,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _DashboardCard(
                            title: 'Approved',
                            subtitle: 'Ready to serve',
                            mainText: '$approved',
                            color: _purple,
                          ),
                        ),
                        const SizedBox(width: 16),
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

              // Add Book Appointment button (ALWAYS SHOW)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await _showBookAppointmentDialog(context);
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Book Appointment'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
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

              // Show message if no appointments, otherwise show list
              if (list.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Text(
                      'No appointments yet.\nBook your first appointment!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ),
                )
              else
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
                                    onSelected: (value) =>
                                        _changeStatus(a, value),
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
                                    ],
                                    child: const Icon(
                                      Icons.more_horiz,
                                      size: 22,
                                    ),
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

  Future<void> _showBookAppointmentDialog(BuildContext context) async {
    try {
      final services = await ApiService.getServices();
      final pets = await ApiService.getUserPets(widget.userId);

      if (pets.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Please add a pet first')));
        return;
      }

      if (!mounted) return;

      Pet? selectedPet = pets.first;
      ClinicService? selectedService = services.isNotEmpty
          ? services.first
          : null;
      DateTime selectedDate = DateTime.now();
      TimeOfDay selectedTime = TimeOfDay.now();

      await showDialog(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('Book Appointment'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<Pet>(
                    value: selectedPet,
                    decoration: const InputDecoration(labelText: 'Select Pet'),
                    items: pets
                        .map(
                          (p) =>
                              DropdownMenuItem(value: p, child: Text(p.name)),
                        )
                        .toList(),
                    onChanged: (val) => setDialogState(() => selectedPet = val),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<ClinicService>(
                    value: selectedService,
                    decoration: const InputDecoration(
                      labelText: 'Select Service',
                    ),
                    items: services
                        .map(
                          (s) =>
                              DropdownMenuItem(value: s, child: Text(s.name)),
                        )
                        .toList(),
                    onChanged: (val) =>
                        setDialogState(() => selectedService = val),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    title: const Text('Date'),
                    subtitle: Text(
                      '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}',
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        setDialogState(() => selectedDate = date);
                      }
                    },
                  ),
                  ListTile(
                    title: const Text('Time'),
                    subtitle: Text(
                      '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                    ),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: selectedTime,
                      );
                      if (time != null) {
                        setDialogState(() => selectedTime = time);
                      }
                    },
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
                  if (selectedPet == null || selectedService == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please select pet and service'),
                      ),
                    );
                    return;
                  }

                  final appointmentTime =
                      '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')} ${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}:00';

                  try {
                    await ApiService.createAppointment(
                      Appointment(
                        userId: widget.userId,
                        petId: selectedPet!.id!,
                        serviceId: selectedService!.id,
                        appointmentTime: appointmentTime,
                        status: 'Pending',
                      ),
                    );

                    if (!context.mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Appointment booked successfully'),
                      ),
                    );
                    _refresh();
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('Error: $e')));
                  }
                },
                child: const Text('Book'),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading data: $e')));
    }
  }
}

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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14, color: Colors.white70),
          ),
          const Spacer(),
          Text(
            mainText,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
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

/// ----- Pets Screen -----

class UserPetsScreen extends StatefulWidget {
  final int userId;

  const UserPetsScreen({super.key, required this.userId});

  @override
  State<UserPetsScreen> createState() => _UserPetsScreenState();
}

class _UserPetsScreenState extends State<UserPetsScreen> {
  late Future<List<Pet>> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetchPets();
  }

  Future<List<Pet>> _fetchPets() async {
    final allPets = await ApiService.getAllPets();
    return allPets.where((p) => p.ownerId == widget.userId).toList();
  }

  void _refresh() {
    setState(() {
      _future = _fetchPets();
    });
  }

  Future<void> _showAddPetDialog() async {
    final nameController = TextEditingController();
    final speciesController = TextEditingController();
    final breedController = TextEditingController();
    final notesController = TextEditingController();
    String selectedGender = 'Unknown';
    DateTime? birthDate;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Pet'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Pet Name *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: speciesController,
                  decoration: const InputDecoration(
                    labelText: 'Species * (e.g., Dog, Cat)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: breedController,
                  decoration: const InputDecoration(
                    labelText: 'Breed (optional)',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedGender,
                  decoration: const InputDecoration(labelText: 'Gender'),
                  items: ['Male', 'Female', 'Unknown']
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (val) =>
                      setDialogState(() => selectedGender = val ?? 'Unknown'),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Birth Date (optional)'),
                  subtitle: Text(
                    birthDate != null
                        ? '${birthDate!.year}-${birthDate!.month.toString().padLeft(2, '0')}-${birthDate!.day.toString().padLeft(2, '0')}'
                        : 'Not set',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setDialogState(() => birthDate = date);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesController,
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
                if (nameController.text.isEmpty ||
                    speciesController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Name and species are required'),
                    ),
                  );
                  return;
                }

                try {
                  await ApiService.createPet(
                    Pet(
                      ownerId: widget.userId,
                      name: nameController.text,
                      species: speciesController.text,
                      breed: breedController.text.isEmpty
                          ? null
                          : breedController.text,
                      gender: selectedGender,
                      birthDate: birthDate != null
                          ? '${birthDate!.year}-${birthDate!.month.toString().padLeft(2, '0')}-${birthDate!.day.toString().padLeft(2, '0')}'
                          : null,
                      notes: notesController.text.isEmpty
                          ? null
                          : notesController.text,
                    ),
                  );

                  if (!context.mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pet added successfully')),
                  );
                  _refresh();
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditPetDialog(Pet pet) async {
    final nameController = TextEditingController(text: pet.name);
    final speciesController = TextEditingController(text: pet.species);
    final breedController = TextEditingController(text: pet.breed ?? '');
    final notesController = TextEditingController(text: pet.notes ?? '');
    String selectedGender = pet.gender ?? 'Unknown';
    DateTime? birthDate;

    // Parse existing birth date if available
    if (pet.birthDate != null && pet.birthDate!.isNotEmpty) {
      try {
        final parts = pet.birthDate!.split('-');
        birthDate = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
      } catch (e) {
        // If parsing fails, leave birthDate as null
      }
    }

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Pet'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Pet Name *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: speciesController,
                  decoration: const InputDecoration(
                    labelText: 'Species * (e.g., Dog, Cat)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: breedController,
                  decoration: const InputDecoration(
                    labelText: 'Breed (optional)',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedGender,
                  decoration: const InputDecoration(labelText: 'Gender'),
                  items: ['Male', 'Female', 'Unknown']
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (val) =>
                      setDialogState(() => selectedGender = val ?? 'Unknown'),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Birth Date (optional)'),
                  subtitle: Text(
                    birthDate != null
                        ? '${birthDate!.year}-${birthDate!.month.toString().padLeft(2, '0')}-${birthDate!.day.toString().padLeft(2, '0')}'
                        : 'Not set',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: birthDate ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setDialogState(() => birthDate = date);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesController,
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
                if (nameController.text.isEmpty ||
                    speciesController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Name and species are required'),
                    ),
                  );
                  return;
                }

                try {
                  await ApiService.updatePet(
                    pet.id!,
                    Pet(
                      id: pet.id,
                      ownerId: widget.userId,
                      name: nameController.text,
                      species: speciesController.text,
                      breed: breedController.text.isEmpty
                          ? null
                          : breedController.text,
                      gender: selectedGender,
                      birthDate: birthDate != null
                          ? '${birthDate!.year}-${birthDate!.month.toString().padLeft(2, '0')}-${birthDate!.day.toString().padLeft(2, '0')}'
                          : null,
                      notes: notesController.text.isEmpty
                          ? null
                          : notesController.text,
                    ),
                  );

                  if (!context.mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pet updated successfully')),
                  );
                  _refresh();
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deletePet(Pet pet) async {
    if (pet.id == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Error: Pet ID is missing')));
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Pet'),
        content: Text('Are you sure you want to delete ${pet.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ApiService.deletePet(pet.id!);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pet deleted successfully')),
        );
        _refresh();
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _showAddPetDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Pet'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: FutureBuilder<List<Pet>>(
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
                    child: Dismissible(
                      key: Key('pet_${p.id}'),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (direction) async {
                        await _deletePet(p);
                        return false; // Prevent automatic dismissal
                      },
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.delete,
                          color: Colors.white,
                          size: 28,
                        ),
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
                          '${p.species}${p.breed != null ? ' • ${p.breed}' : ''}',
                          style: const TextStyle(fontSize: 13),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.grey),
                              onPressed: () => _showEditPetDialog(p),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deletePet(p),
                            ),
                          ],
                        ),
                        onTap: () => _showEditPetDialog(p),
                      ),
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

/// ----- Medical Records by Service -----

class UserRecordsByServiceScreen extends StatefulWidget {
  final int userId;

  const UserRecordsByServiceScreen({super.key, required this.userId});

  @override
  State<UserRecordsByServiceScreen> createState() =>
      _UserRecordsByServiceScreenState();
}

class _UserRecordsByServiceScreenState
    extends State<UserRecordsByServiceScreen> {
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
          _future = _fetchUserRecords(_selected!.id);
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

  Future<List<MedicalRecord>> _fetchUserRecords(int serviceId) async {
    final allRecords = await ApiService.getRecordsByService(serviceId);
    // Filter records for current user's pets only
    return allRecords.where((r) => r.ownerId == widget.userId).toList();
  }

  void _onServiceChanged(ClinicService? s) {
    setState(() {
      _selected = s;
      if (s != null) {
        _future = _fetchUserRecords(s.id);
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
