import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:senior/main.dart';
import 'package:senior/admin.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyCBZUI3aqypu3Khs6U2vnRb5RMGv-FkLvI",
      authDomain: "seniorpro-47bbe.firebaseapp.com",
      projectId: "seniorpro-47bbe",
      storageBucket: "seniorpro-47bbe.firebasestorage.app",
      messagingSenderId: "685566656996",
      appId: "1:685566656996:web:56b1c68b3be617ea2647f1",
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "GO SPORT",
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MyWidget(),
    );
  }
}

class MyWidget extends StatefulWidget {
  const MyWidget({super.key});

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'images/1.png',
                width: 250,
                height: 150,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 20),
              const Text(
                "Welcome to GO SPORT!",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Your journey to victory starts here!",
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
              const SizedBox(height: 10),
              const Text(
                "Join the competition, unleash your potential!",
                style: TextStyle(fontSize: 18, color: Colors.black54),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                "Play hard, win big!",
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
              const SizedBox(height: 30),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    Divider(),
                    Text(
                      "🏆 Features:",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "• Manage and join tournaments easily.",
                      style: TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                    Text(
                      "• View live match results and standings.",
                      style: TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                    Divider(),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => LoginPage()),
                  );
                },
                child: const Text("Start", style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/////////////////////////////////////////////////////////////

class TournamentSelection extends StatelessWidget {
  const TournamentSelection({super.key});

  @override
  Widget build(BuildContext context) {
    User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(user != null ? "Homepage User" : "Homepage Guest"),
        backgroundColor: Colors.blue,
        actions: [
          if (user != null) ...[
            IconButton(
              icon: const Icon(Icons.supervised_user_circle),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const UserInfoPage()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage()),
                );
              },
            ),
          ],
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (user != null) ...[
                Column(
                  children: [
                    _buildElevatedButton("My Tournaments", () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => MyTournamentsPage()),
                      );
                    }),
                    const SizedBox(height: 10),
                    _buildElevatedButton("Create Tournament", () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => CreateTournamentPage()),
                      );
                    }),
                    const SizedBox(height: 10),
                    _buildElevatedButton("Registered Tournaments", () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => RegisteredTournamentsPage()),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 30),
              ],
              const Text(
                "Choose your sport!",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent,
                ),
              ),
              const SizedBox(height: 30),
              Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: [
                  _buildSportButton(
                      Icons.sports_soccer, Colors.blue, "Football", context),
                  _buildSportButton(Icons.sports_basketball, Colors.orange,
                      "Basketball", context),
                  _buildSportButton(
                      Icons.sports_tennis, Colors.green, "Tennis", context),
                  _buildSportButton(Icons.sports_volleyball, Colors.red,
                      "Volleyball", context),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildElevatedButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.black,
        backgroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      onPressed: onPressed,
      child: Text(label, style: const TextStyle(fontSize: 16)),
    );
  }

  Widget _buildSportButton(
      IconData icon, Color color, String label, BuildContext context) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icon, size: 50, color: color),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TournamentListPage(sport: label),
              ),
            );
          },
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

////////////////////////////////////////////
///edit
/////////////////////////////////////////////

class UserInfoPage extends StatefulWidget {
  const UserInfoPage({super.key});

  @override
  _UserInfoPageState createState() => _UserInfoPageState();
}

class _UserInfoPageState extends State<UserInfoPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late String uid;
  late String name;
  late String mobile;
  late String email;
  late String role;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();

  bool _isEditing = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserData();
  }

  Future<void> _loadCurrentUserData() async {
    try {
      User? currentUser = _auth.currentUser;

      if (currentUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No user logged in')),
        );
        return;
      }

      uid = currentUser.uid;
      email = currentUser.email ?? "No email";

      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(uid).get();

      if (userDoc.exists) {
        setState(() {
          name = userDoc['name'] ?? "No name";
          mobile = userDoc['mobile'] ?? "No mobile";
          role = userDoc['role'] ?? "No role";

          _nameController.text = name;
          _mobileController.text = mobile;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User data not found')),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading user data: $e')),
      );
    }
  }

  Future<void> _updateUserData() async {
    if (_formKey.currentState!.validate()) {
      try {
        setState(() {
          _isLoading = true;
        });

        await _firestore.collection('users').doc(uid).update({
          'name': _nameController.text,
          'mobile': _mobileController.text,
        });

        setState(() {
          name = _nameController.text;
          mobile = _mobileController.text;
          _isEditing = false;
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update profile: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Colors.blue,
        centerTitle: true,
        elevation: 0,
        actions: [
          if (!_isEditing && !_isLoading)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => setState(() => _isEditing = true),
              tooltip: 'Edit Profile',
            )
          else if (_isEditing)
            TextButton(
              onPressed: _isLoading ? null : _updateUserData,
              child: Text(
                'SAVE',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 30,
                          child: Icon(Icons.person, size: 30),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              role.toUpperCase(),
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildInfoCard(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: email,
                        ),
                        const SizedBox(height: 16),
                        _buildInfoCard(
                          icon: Icons.work_outline,
                          label: 'Role',
                          value: role,
                        ),
                        const SizedBox(height: 16),
                        _buildEditableField(
                          controller: _nameController,
                          icon: Icons.person_outline,
                          label: 'Full Name',
                          isEditing: _isEditing,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildEditableField(
                          controller: _mobileController,
                          icon: Icons.phone_outlined,
                          label: 'Mobile Number',
                          isEditing: _isEditing,
                          keyboardType: TextInputType.phone,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your mobile number';
                            }
                            if (!RegExp(r'^\d{8}$').hasMatch(value)) {
                              return 'Mobile number must be exactly 8 digits';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  if (_isEditing) ...[
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isLoading
                                ? null
                                : () {
                                    setState(() {
                                      _isEditing = false;
                                      _nameController.text = name;
                                      _mobileController.text = mobile;
                                    });
                                  },
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: FilledButton(
                            onPressed: _isLoading ? null : _updateUserData,
                            child: const Text('Save Changes'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 24, color: Colors.grey.shade600),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableField({
    required TextEditingController controller,
    required IconData icon,
    required String label,
    required bool isEditing,
    required String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 24, color: Colors.grey.shade600),
          const SizedBox(width: 16),
          Expanded(
            child: TextFormField(
              controller: controller,
              decoration: InputDecoration(
                labelText: label,
                border: InputBorder.none,
              ),
              enabled: isEditing,
              validator: validator,
              keyboardType: keyboardType,
            ),
          ),
        ],
      ),
    );
  }
}

///////////////////////////////////////////
class TournamentListPage extends StatefulWidget {
  final String sport;

  const TournamentListPage({Key? key, required this.sport}) : super(key: key);

  @override
  _TournamentListPageState createState() => _TournamentListPageState();
}

class _TournamentListPageState extends State<TournamentListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedTournamentType = 'Teams';
  final User? _currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<bool> _isCreatorOrManager(String tournamentId) async {
    if (_currentUser == null) return false;

    final doc = await FirebaseFirestore.instance
        .collection('tournaments')
        .doc(tournamentId)
        .get();

    if (!doc.exists) return false;

    final data = doc.data()!;
    final creatorId = data['creatorId'] as String;
    final coManagers = data['co_managers'] as List<dynamic>? ?? [];

    return _currentUser.uid == creatorId ||
        coManagers.contains(_currentUser.uid);
  }

  Future<bool> _canRegister(String tournamentId) async {
    final tournamentDoc = await FirebaseFirestore.instance
        .collection('tournaments')
        .doc(tournamentId)
        .get();

    if (!tournamentDoc.exists) return false;

    final endDateStr = tournamentDoc['start_date'];

    if (endDateStr is String) {
      try {
        final endDate = DateTime.parse(endDateStr);
        final now = DateTime.now();
        return now.isBefore(endDate);
      } catch (e) {
        print("Invalid date format: $endDateStr");
        return false;
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text('${widget.sport} Tournaments'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.blue,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.black,
          tabs: const [
            Tab(text: 'Teams'),
            Tab(text: 'Players'),
          ],
          onTap: (index) {
            setState(() {
              _selectedTournamentType = index == 0 ? 'Teams' : 'Players';
            });
          },
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTournamentList('Teams'),
          _buildTournamentList('Players'),
        ],
      ),
    );
  }

  Widget _buildTournamentList(String type) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('tournaments')
          .where('sport', isEqualTo: widget.sport)
          .where('registration_type', isEqualTo: type)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No tournaments found.'));
        }

        var tournaments = snapshot.data!.docs;

        return ListView.builder(
          itemCount: tournaments.length,
          itemBuilder: (context, index) {
            var doc = tournaments[index];
            var data = doc.data() as Map<String, dynamic>?;

            if (data == null) {
              return const SizedBox(); // Skip null data
            }

            return Card(
              margin: EdgeInsets.all(8.0),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.all(10),
                leading: CircleAvatar(
                  backgroundImage: data['icon'] != null
                      ? (data['icon'].toString().startsWith('http')
                          ? NetworkImage(data['icon'])
                          : AssetImage(data['icon']) as ImageProvider)
                      : AssetImage('assets/default_icon.png'),
                  radius: 24,
                ),
                title: Text(
                  data['name'] ?? 'Unnamed Tournament',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.black87),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 8),
                    Text('Sport: ${data['sport'] ?? 'N/A'}'),
                    Text('Type: ${data['registration_type'] ?? 'N/A'}'),
                    Text('Start Date: ${data['start_date'] ?? 'N/A'}'),
                    Text('End Date: ${data['end_date'] ?? 'N/A'}'),
                    Text('Available Teams: ${data['teams'] ?? '0'}'),
                    Text('Tournament System: ${data['type'] ?? 'N/A'}')
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                TournamentDetailsPage(tournamentId: doc.id),
                          ),
                        );
                      },
                      child: const Text("Show Details"),
                    ),
                    TextButton(
                      onPressed: () {
                        if (_selectedTournamentType == 'Teams') {
                          _showAddTeamForm(doc.id, data['teams'] ?? 0);
                        } else {
                          _showAddPlayerForm(doc.id);
                        }
                      },
                      child: Text(
                        _selectedTournamentType == 'Teams'
                            ? "Add Team"
                            : "Register Player",
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAddTeamForm(String tournamentId, int currentTeams) async {
    if (_currentUser == null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
      return;
    }

    final isCreatorOrManager = await _isCreatorOrManager(tournamentId);
    if (isCreatorOrManager) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Tournament managers cannot register as participants')),
      );
      return;
    }

    final alreadyRegistered = await FirebaseFirestore.instance
        .collection('teams')
        .where('tournamentId', isEqualTo: tournamentId)
        .where('userId', isEqualTo: _currentUser.uid)
        .get();
    if (alreadyRegistered.docs.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You have already registered a team')),
      );
      return;
    }

    final canRegister = await _canRegister(tournamentId);
    if (!canRegister) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Registration is closed for this tournament')),
      );
      return;
    }

    if (currentTeams <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No more teams can be added to this tournament')),
      );
      return;
    }

    String? teamName;
    String? coachName;
    List<String?> playerNames = List.filled(15, null);
    List<String?> shirtNumbers = List.filled(15, null);
    int maxPlayers = 0;

    final tournamentDoc = await FirebaseFirestore.instance
        .collection('tournaments')
        .doc(tournamentId)
        .get();
    final sport = tournamentDoc['sport'] as String;

    maxPlayers = sport == 'Football'
        ? 15
        : sport == 'Basketball' || sport == 'Volleyball'
            ? 12
            : 2;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Team'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  onChanged: (value) => teamName = value,
                  decoration:
                      const InputDecoration(hintText: "Enter team name"),
                ),
                TextField(
                  onChanged: (value) => coachName = value,
                  decoration:
                      const InputDecoration(hintText: "Enter coach name"),
                ),
                const SizedBox(height: 10),
                for (int i = 0; i < maxPlayers; i++) ...[
                  TextField(
                    onChanged: (value) => playerNames[i] = value,
                    decoration:
                        InputDecoration(hintText: "Enter player ${i + 1} name"),
                  ),
                  TextField(
                    onChanged: (value) => shirtNumbers[i] = value,
                    decoration: InputDecoration(
                        hintText: "Enter player ${i + 1} shirt number"),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final enteredShirts = shirtNumbers
                    .where((s) => s != null && s.isNotEmpty)
                    .map((s) => int.tryParse(s!))
                    .toList();

                final hasInvalidShirts =
                    enteredShirts.any((num) => num == null || num <= 0);
                final hasDuplicateShirts =
                    enteredShirts.toSet().length != enteredShirts.length;

                if (hasInvalidShirts) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content:
                            Text('All shirt numbers must be positive numbers')),
                  );
                  return;
                }

                if (hasDuplicateShirts) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Each player must have a unique shirt number')),
                  );
                  return;
                }

                if (teamName != null && teamName!.isNotEmpty) {
                  await FirebaseFirestore.instance
                      .collection('tournaments')
                      .doc(tournamentId)
                      .update({'teams': currentTeams - 1});

                  await FirebaseFirestore.instance.collection('teams').add({
                    'tournamentId': tournamentId,
                    'userId': _currentUser.uid,
                    'name': teamName,
                    'coach': coachName,
                    'timestamp': FieldValue.serverTimestamp(),
                    'players': playerNames
                        .where((p) => p != null && p.isNotEmpty)
                        .toList(),
                    'shirt_numbers': shirtNumbers
                        .where((s) => s != null && s.isNotEmpty)
                        .toList(),
                  });

                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Team "$teamName" added successfully!')),
                  );
                }
              },
              child: const Text('Add'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  void _showAddPlayerForm(String tournamentId) async {
    if (_currentUser == null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
      return;
    }

    final isCreatorOrManager = await _isCreatorOrManager(tournamentId);
    if (isCreatorOrManager) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Tournament managers cannot register as participants')),
      );
      return;
    }

    final canRegister = await _canRegister(tournamentId);
    if (!canRegister) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Registration is closed for this tournament')),
      );
      return;
    }

    final already = await FirebaseFirestore.instance
        .collection('teams')
        .where('tournamentId', isEqualTo: tournamentId)
        .where('player_ids', arrayContains: _currentUser.uid)
        .get();
    if (already.docs.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('You have already registered in this tournament')),
      );
      return;
    }

    String? playerName;
    String? selectedTeam;
    String? shirtNumber;

    final teamsSnapshot = await FirebaseFirestore.instance
        .collection('teams')
        .where('tournamentId', isEqualTo: tournamentId)
        .get();

    final availableTeams = teamsSnapshot.docs.where((doc) {
      final players = List<String>.from(doc['players'] as List<dynamic>);
      final maxPlayers = doc['max_players'] as int;
      return players.length < maxPlayers;
    }).toList();

    if (availableTeams.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All teams are full')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Register as Player'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Select Team'),
                items: availableTeams.map((doc) {
                  final name = doc['name'] as String;
                  final players =
                      List<String>.from(doc['players'] as List<dynamic>);
                  final maxPlayers = doc['max_players'] as int;
                  return DropdownMenuItem(
                    value: name,
                    child: Text('$name (${players.length}/$maxPlayers)'),
                  );
                }).toList(),
                onChanged: (value) => selectedTeam = value,
              ),
              TextField(
                onChanged: (value) => playerName = value,
                decoration: const InputDecoration(hintText: "Enter your name"),
              ),
              TextField(
                onChanged: (value) => shirtNumber = value,
                decoration:
                    const InputDecoration(hintText: "Enter T-shirt number"),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final shirtNum = int.tryParse(shirtNumber ?? '');
                if (playerName != null &&
                    playerName!.isNotEmpty &&
                    selectedTeam != null &&
                    shirtNumber != null &&
                    shirtNumber!.isNotEmpty &&
                    shirtNum != null &&
                    shirtNum > 0) {
                  final teamDoc = availableTeams
                      .firstWhere((doc) => doc['name'] == selectedTeam);
                  await FirebaseFirestore.instance
                      .collection('teams')
                      .doc(teamDoc.id)
                      .update({
                    'players': FieldValue.arrayUnion([playerName]),
                    'shirt_numbers': FieldValue.arrayUnion([shirtNumber]),
                    'player_ids': FieldValue.arrayUnion([_currentUser.uid]),
                  });
                  await FirebaseFirestore.instance
                      .collection('tournaments')
                      .doc(tournamentId)
                      .update({
                    'total_players': FieldValue.increment(-1),
                  });
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(
                            'Player "$playerName" registered to team "$selectedTeam"!')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content:
                            Text('Please enter a valid positive shirt number')),
                  );
                }
              },
              child: const Text('Register'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }
}

////////////////////////////////////////////
class TournamentDetailsPage extends StatefulWidget {
  final String tournamentId;

  const TournamentDetailsPage({super.key, required this.tournamentId});

  @override
  State<TournamentDetailsPage> createState() => _TournamentDetailsPageState();
}

class _TournamentDetailsPageState extends State<TournamentDetailsPage> {
  String? tournamentType;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTournamentType();
  }

  Future<void> _fetchTournamentType() async {
    final doc = await FirebaseFirestore.instance
        .collection('tournaments')
        .doc(widget.tournamentId)
        .get();
    setState(() {
      tournamentType = doc.data()?['type'];
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final isKnockout = tournamentType == 'Knockout';

    return DefaultTabController(
      length: isKnockout ? 2 : 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tournament Details'),
          backgroundColor: Colors.blue,
          bottom: TabBar(
            tabs: [
              const Tab(text: 'Matches'),
              if (!isKnockout) const Tab(text: 'Standings'),
              const Tab(text: 'Teams'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            TournamentMatchesPage(tournamentId: widget.tournamentId),
            if (!isKnockout) PointsPage(tournamentId: widget.tournamentId),
            TeamsPage(tournamentId: widget.tournamentId),
          ],
        ),
      ),
    );
  }
}

/////////////////////////////////////////////////////////

class TournamentMatchesPage extends StatelessWidget {
  final String tournamentId;

  const TournamentMatchesPage({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('matches')
            .where('tournamentId', isEqualTo: tournamentId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Failed to load matches.'));
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(child: Text('No matches found.'));
          }

          final Map<String, List<QueryDocumentSnapshot>> roundGroups = {};
          for (var doc in docs) {
            final round = (doc['round'] ?? 'Unknown') as String;
            roundGroups.putIfAbsent(round, () => []).add(doc);
          }

          final rounds = roundGroups.keys.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: rounds.length,
            itemBuilder: (context, index) {
              final round = rounds[index];
              final matches = roundGroups[round]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    round,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...matches.map((matchDoc) {
                    final data = matchDoc.data() as Map<String, dynamic>;

                    final team1 = data['team1'] ?? 'Team 1';
                    final team2 = data['team2'] ?? 'Team 2';
                    final result = data['result'] ?? 'No result';
                    final date = data['date'] ?? '';
                    final time = data['time'] ?? '';

                    String dateTimeDisplay = '';
                    if (date.isNotEmpty && time.isNotEmpty) {
                      dateTimeDisplay = '$date at $time';
                    } else if (date.isNotEmpty) {
                      dateTimeDisplay = date;
                    } else if (time.isNotEmpty) {
                      dateTimeDisplay = time;
                    }

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        title: Text('$team1 vs $team2'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (dateTimeDisplay.isNotEmpty)
                              Text('Scheduled: $dateTimeDisplay'),
                            Text('Result: $result'),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

///////////////////////////////////////////////////////

class RegisteredTournamentsPage extends StatefulWidget {
  @override
  _RegisteredTournamentsPageState createState() =>
      _RegisteredTournamentsPageState();
}

class _RegisteredTournamentsPageState extends State<RegisteredTournamentsPage> {
  late Future<List<QueryDocumentSnapshot>> _futureTournaments;

  @override
  void initState() {
    super.initState();
    _futureTournaments = _fetchRegisteredTournaments();
  }

  Future<List<QueryDocumentSnapshot>> _fetchRegisteredTournaments() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];
    final teamDocs = await FirebaseFirestore.instance
        .collection('teams')
        .where('userId', isEqualTo: uid)
        .get();
    final playerDocs = await FirebaseFirestore.instance
        .collection('teams')
        .where('player_ids', arrayContains: uid)
        .get();
    final ids = <String>{};
    for (var d in teamDocs.docs) {
      ids.add(d['tournamentId'] as String);
    }
    for (var d in playerDocs.docs) {
      ids.add(d['tournamentId'] as String);
    }
    if (ids.isEmpty) return [];
    final tournamentsSnap = await FirebaseFirestore.instance
        .collection('tournaments')
        .where(FieldPath.documentId, whereIn: ids.toList())
        .get();
    return tournamentsSnap.docs;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Registered Tournaments'),
        backgroundColor: Colors.blue,
      ),
      body: FutureBuilder<List<QueryDocumentSnapshot>>(
        future: _futureTournaments,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final tournaments = snapshot.data!;
          if (tournaments.isEmpty) {
            return Center(child: Text('No registered tournaments found.'));
          }
          return ListView.builder(
            itemCount: tournaments.length,
            itemBuilder: (context, index) {
              final doc = tournaments[index];
              final data = doc.data() as Map<String, dynamic>;
              return Card(
                margin: EdgeInsets.all(8.0),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding:
                      EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  leading: CircleAvatar(
                    backgroundImage: data['icon'] != null
                        ? (data['icon'].toString().startsWith('http')
                            ? NetworkImage(data['icon'])
                            : AssetImage(data['icon']) as ImageProvider)
                        : AssetImage('assets/default_icon.png'),
                    radius: 30,
                  ),
                  title: Text(
                    data['name'] ?? 'Unnamed Tournament',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black87),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 4),
                      Text('Sport: ${data['sport'] ?? 'N/A'}'),
                      Text('Type: ${data['registration_type'] ?? 'N/A'}'),
                      Text('Start Date: ${data['start_date'] ?? 'N/A'}'),
                      Text('End Date: ${data['end_date'] ?? 'N/A'}'),
                    ],
                  ),
                  trailing: IconButton(
                    icon: Icon(Icons.arrow_forward_ios),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              TournamentDetailsPage(tournamentId: doc.id),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

//////////////////////////////////////////////////////////////////
class PointsPage extends StatefulWidget {
  final String tournamentId;

  const PointsPage({super.key, required this.tournamentId});

  @override
  _PointsPageState createState() => _PointsPageState();
}

class _PointsPageState extends State<PointsPage> {
  late Stream<QuerySnapshot> _standingsStream;
  String? _sportType;

  @override
  void initState() {
    super.initState();
    _SportType();
    _standingsStream = FirebaseFirestore.instance
        .collection('tournaments')
        .doc(widget.tournamentId)
        .collection('standings')
        .snapshots();
  }

  Future<void> _SportType() async {
    final doc = await FirebaseFirestore.instance
        .collection('tournaments')
        .doc(widget.tournamentId)
        .get();
    if (doc.exists) {
      setState(() {
        _sportType = doc.data()?['sport'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _sportType == null
        ? const Center(child: CircularProgressIndicator())
        : StreamBuilder<QuerySnapshot>(
            stream: _standingsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return const Center(child: Text('Error loading standings.'));
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text('No standings available.'));
              }

              var standings = snapshot.data!.docs;

              standings.sort((a, b) {
                var dataA = a.data() as Map<String, dynamic>;
                var dataB = b.data() as Map<String, dynamic>;

                int pointsComparison =
                    dataB['points'].compareTo(dataA['points']);
                if (pointsComparison == 0) {
                  return dataB['goalDifference']
                      .compareTo(dataA['goalDifference']);
                }
                return pointsComparison;
              });

              bool showLostColumn =
                  !(_sportType == 'Basketball' || _sportType == 'Volleyball');

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(8.0),
                child: DataTable(
                  columns: [
                    const DataColumn(
                        label: Text('Team',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    const DataColumn(
                        label: Text('P',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    const DataColumn(
                        label: Text('W',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    if (showLostColumn)
                      const DataColumn(
                          label: Text('D',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                    const DataColumn(
                        label: Text('L',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    const DataColumn(
                        label: Text('GF',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    const DataColumn(
                        label: Text('GA',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    const DataColumn(
                        label: Text('GD',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    const DataColumn(
                        label: Text('Pts',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: standings.map((doc) {
                    var data = doc.data() as Map<String, dynamic>;

                    return DataRow(cells: [
                      DataCell(Text(data['teamId'].toString())),
                      DataCell(Text(data['played'].toString())),
                      DataCell(Text(data['won'].toString())),
                      if (showLostColumn)
                        DataCell(Text(data['drawn'].toString())),
                      DataCell(Text(data['lost'].toString())),
                      DataCell(Text(data['goalsFor'].toString())),
                      DataCell(Text(data['goalsAgainst'].toString())),
                      DataCell(Text(data['goalDifference'].toString())),
                      DataCell(Text(data['points'].toString())),
                    ]);
                  }).toList(),
                ),
              );
            },
          );
  }
}

///////////////////////////////////////////////////////////////////////////////
class TeamsPage extends StatelessWidget {
  final String tournamentId;

  const TeamsPage({super.key, required this.tournamentId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('teams')
          .where('tournamentId', isEqualTo: tournamentId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(child: Text('Failed to load teams.'));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No teams found.'));
        }

        final teams = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(8.0),
          itemCount: teams.length,
          itemBuilder: (context, index) {
            final teamData = teams[index].data() as Map<String, dynamic>;

            final teamName = teamData['name'] ?? 'Unknown Team';
            final coachName = teamData['coach'] ?? 'Unknown Coach';
            final players = List<String>.from(teamData['players'] ?? []);
            final shirtNumbers =
                List<String>.from(teamData['shirt_numbers'] ?? []);

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      teamName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Coach: $coachName',
                        style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 8),
                    const Text('Players:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    ...List.generate(players.length, (i) {
                      return Text(
                        '${players[i]} (Shirt No: ${shirtNumbers[i]})',
                        style: const TextStyle(fontSize: 14),
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
