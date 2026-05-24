import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:senior/main.dart';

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
  runApp(MyApp());
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return Scaffold(
        body: Center(child: Text("User not logged in.")),
      );
    }

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar:
                AppBar(title: Text("Home Page"), backgroundColor: Colors.blue),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          print("Firestore Error: ${snapshot.error}");
          return Scaffold(
            appBar:
                AppBar(title: Text("Home Page"), backgroundColor: Colors.blue),
            body: Center(child: Text("Error fetching user data")),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          print("No user data found in Firestore.");
          return Scaffold(
            appBar:
                AppBar(title: Text("Home Page"), backgroundColor: Colors.blue),
            body: Center(child: Text("User data not found.")),
          );
        }

        Map<String, dynamic>? userData =
            snapshot.data!.data() as Map<String, dynamic>?;
        String name = userData?['name'] ?? "User";

        return Scaffold(
          appBar: AppBar(
            title: Text("Home Page"),
            backgroundColor: Colors.blue,
            actions: [
              IconButton(
                icon: Icon(Icons.logout),
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  Navigator.pushReplacementNamed(context, '/login');
                },
              )
            ],
          ),
          body: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Welcome, $name!",
                      style: TextStyle(fontSize: 24),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => CreateTournamentPage()),
                        );
                      },
                      child: Text("Add Tournament"),
                    ),
                    SizedBox(height: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => TournamentListPage()),
                        );
                      },
                      child: Text("Show Tournament"),
                    ),
                    SizedBox(height: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => Admins()),
                        );
                      },
                      child: Text("Admins"),
                    ),
                    SizedBox(height: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => Users()),
                        );
                      },
                      child: Text("Users"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
/////////////////////////////////////////////

class Admins extends StatefulWidget {
  const Admins({super.key});

  @override
  State<Admins> createState() => _AdminsState();
}

class _AdminsState extends State<Admins> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _mobileNumberController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      String email = _emailController.text.trim();
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: _passwordController.text.trim(),
      );

      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'name': _nameController.text.trim(),
        'email': email,
        'mobile': _mobileNumberController.text.trim(),
        'role': 'admin',
        'createdAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Add Admin is Successful!")),
      );

      _formKey.currentState!.reset();
      _emailController.clear();
      _passwordController.clear();
      _mobileNumberController.clear();
      _nameController.clear();
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Add Admin is Failed")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Admin"),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Add New Admin",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueAccent,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: "Name",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.blueAccent),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.blue),
                    ),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? "Enter your name" : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _mobileNumberController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: "Number",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.blueAccent),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.blue),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Enter Mobile Number";
                    }
                    if (value.length != 8) {
                      return "Mobile number must be exactly 8 digits";
                    }
                    if (!RegExp(r'^\d{8}$').hasMatch(value)) {
                      return "Only digits are allowed";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.blueAccent),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.blue),
                    ),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) =>
                      value!.contains("@") ? null : "Enter a valid email",
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: "Password",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.blueAccent),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.blue),
                    ),
                  ),
                  obscureText: true,
                  validator: (value) =>
                      value!.length >= 6 ? null : "Password must be 6+ chars",
                ),
                const SizedBox(height: 20),
                _isLoading
                    ? CircularProgressIndicator()
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 15),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _signUp,
                        child: const Text(
                          "Add",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

//////////////////////////////////////////

class Users extends StatefulWidget {
  const Users({super.key});

  @override
  State<Users> createState() => _UsersState();
}

class _UsersState extends State<Users> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();

  DocumentSnapshot? _foundUser;
  String? _errorMessage;

  Future<void> _searchUserByEmail(String email) async {
    setState(() {
      _foundUser = null;
      _errorMessage = null;
    });

    try {
      final result = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (result.docs.isNotEmpty) {
        setState(() {
          _foundUser = result.docs.first;
          final data = _foundUser!.data() as Map<String, dynamic>;
          _nameController.text = data['name'] ?? '';
          _mobileController.text = data['mobile'] ?? '';
        });
      } else {
        setState(() {
          _errorMessage = 'No user found with this email.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error searching user: $e';
      });
    }
  }

  Future<void> _updateUser() async {
    if (_foundUser == null) return;

    try {
      await _firestore.collection('users').doc(_foundUser!.id).update({
        'name': _nameController.text.trim(),
        'mobile': _mobileController.text.trim(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $e')),
      );
    }
  }

  Future<void> _deleteUser() async {
    if (_foundUser == null) return;

    try {
      await _firestore.collection('users').doc(_foundUser!.id).delete();

      setState(() {
        _foundUser = null;
        _emailController.clear();
        _nameController.clear();
        _mobileController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _foundUser?.data() as Map<String, dynamic>?;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Find & Edit User by Email"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Enter Email',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () =>
                      _searchUserByEmail(_emailController.text.trim()),
                ),
              ),
              onSubmitted: (value) => _searchUserByEmail(value.trim()),
            ),
            const SizedBox(height: 20),
            if (_errorMessage != null)
              Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            if (user != null) ...[
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _mobileController,
                decoration: const InputDecoration(
                  labelText: 'Mobile',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _updateUser,
                      icon: const Icon(Icons.save),
                      label: const Text('Update'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _deleteUser,
                      style:
                          ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      icon: const Icon(Icons.delete),
                      label: const Text('Delete'),
                    ),
                  ),
                ],
              )
            ]
          ],
        ),
      ),
    );
  }
}

/////////////////////////////////////////
///Create tournament page
////////////////////////////////////////

class CreateTournamentPage extends StatefulWidget {
  @override
  _CreateTournamentPageState createState() => _CreateTournamentPageState();
}

class _CreateTournamentPageState extends State<CreateTournamentPage> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _startDate = TextEditingController();
  final TextEditingController _endDate = TextEditingController();
  final TextEditingController _teams = TextEditingController();

  String selectedSport = 'Football';
  final List<String> _sports = [
    'Football',
    'Tennis',
    'Basketball',
    'Volleyball'
  ];

  String _selectedType = 'Knockout';
  final List<String> _tournamentTypes = ['Knockout', 'Points League'];

  String _registrationType = 'Teams';
  final List<String> _registrationTypes = ['Teams', 'Players'];

  String? selectedImage;
  final List<String> _images = [
    'images/2.jpg',
    'images/3.png',
    'images/4.png',
    'images/6.png',
  ];

  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    DateTime currentDate = DateTime.now();
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: currentDate,
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<bool> _isTournamentNameAvailable(
      String name, String type, String sport) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('tournaments')
        .where('name', isEqualTo: name)
        .where('type', isEqualTo: type)
        .where('sport', isEqualTo: sport)
        .get();
    return snapshot.docs.isEmpty;
  }

  void _saveTournament() async {
    if (!formKey.currentState!.validate()) return;

    bool isAvailable = await _isTournamentNameAvailable(
        _name.text, _selectedType, selectedSport);
    if (!isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'A tournament with the same name, type, and sport already exists!')),
      );
      return;
    }

    int maxPlayers;
    int minPlayers = 0;
    switch (selectedSport) {
      case 'Football':
        maxPlayers = 15;
        break;
      case 'Basketball':
      case 'Volleyball':
        maxPlayers = 12;
        break;
      case 'Tennis':
        maxPlayers = 2;
        minPlayers = 1;
        break;
      default:
        maxPlayers = 0;
    }

    int numberOfTeams = int.parse(_teams.text);
    int initialTotalPlayers =
        _registrationType == 'Players' ? numberOfTeams * maxPlayers : 0;
    String userId = FirebaseAuth.instance.currentUser?.uid ?? 'unknown';

    DocumentReference tournamentRef =
        await FirebaseFirestore.instance.collection('tournaments').add({
      'name': _name.text,
      'description': _description.text,
      'sport': selectedSport,
      'type': _selectedType,
      'registration_type': _registrationType,
      'start_date': _startDate.text,
      'end_date': _endDate.text,
      'teams': numberOfTeams,
      'creatorId': userId,
      'max_players': maxPlayers,
      'min_players': minPlayers,
      'total_players': initialTotalPlayers,
      'icon': selectedImage,
    });

    if (_registrationType == 'Players') {
      for (int i = 1; i <= numberOfTeams; i++) {
        await FirebaseFirestore.instance.collection('teams').add({
          'tournamentId': tournamentRef.id,
          'name': 'Team $i',
          'coach': '',
          'timestamp': FieldValue.serverTimestamp(),
          'players': [],
          'shirt_numbers': [],
          'max_players': maxPlayers,
          'min_players': minPlayers,
        });
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tournament Created Successfully!')),
    );
    formKey.currentState!.reset();
    _name.clear();
    _description.clear();
    _startDate.clear();
    _endDate.clear();
    _teams.clear();
    setState(() {
      selectedImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Tournament'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _name,
                  decoration: InputDecoration(labelText: 'Tournament Name'),
                  validator: (value) => value!.isEmpty ? 'Enter a name' : null,
                ),
                TextFormField(
                  controller: _description,
                  decoration: InputDecoration(labelText: 'Description'),
                  validator: (value) =>
                      value!.isEmpty ? 'Enter a description' : null,
                ),
                DropdownButtonFormField(
                  value: selectedSport,
                  items: _sports
                      .map((sport) =>
                          DropdownMenuItem(value: sport, child: Text(sport)))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => selectedSport = value.toString()),
                  decoration: InputDecoration(labelText: 'Select Sport'),
                ),
                DropdownButtonFormField(
                  value: _selectedType,
                  items: selectedSport == 'Tennis'
                      ? [
                          DropdownMenuItem(
                              value: 'Knockout', child: Text('Knockout'))
                        ]
                      : _tournamentTypes
                          .map((type) =>
                              DropdownMenuItem(value: type, child: Text(type)))
                          .toList(),
                  onChanged: selectedSport == 'Tennis'
                      ? null
                      : (value) {
                          setState(() {
                            _selectedType = value.toString();
                            _teams.clear();
                          });
                        },
                  decoration: InputDecoration(labelText: 'Tournament Type'),
                ),
                DropdownButtonFormField(
                  value: _registrationType,
                  items: _registrationTypes
                      .map((type) =>
                          DropdownMenuItem(value: type, child: Text(type)))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _registrationType = value.toString()),
                  decoration: InputDecoration(labelText: 'Registration Type'),
                ),
                TextFormField(
                  controller: _startDate,
                  decoration: InputDecoration(labelText: 'Start Date'),
                  readOnly: true,
                  onTap: () => _selectDate(context, _startDate),
                  validator: (value) =>
                      value!.isEmpty ? 'Enter a start date' : null,
                ),
                TextFormField(
                  controller: _endDate,
                  decoration: InputDecoration(labelText: 'End Date'),
                  readOnly: true,
                  onTap: () => _selectDate(context, _endDate),
                  validator: (value) {
                    if (value!.isEmpty) return 'Enter an end date';
                    DateTime startDate = DateTime.tryParse(_startDate.text)!;
                    DateTime endDate = DateTime.tryParse(value)!;
                    if (endDate.isBefore(startDate)) {
                      return 'End date must be after start date';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _teams,
                  decoration: InputDecoration(labelText: 'Number of Teams'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value!.isEmpty) return 'Enter number of teams';
                    int? t = int.tryParse(value);
                    if (t == null || t <= 0)
                      return 'Enter a valid number of teams';

                    if (_selectedType == 'Knockout' &&
                        ![2, 4, 8, 16].contains(t)) {
                      return 'For Knockout tournaments, number of teams must 2, 4, 8, 16';
                    }

                    return null;
                  },
                ),
                DropdownButtonFormField<String>(
                  value: selectedImage,
                  decoration: InputDecoration(labelText: 'Choose Icon'),
                  items: _images.map((path) {
                    return DropdownMenuItem<String>(
                      value: path,
                      child: Row(
                        children: [
                          Image.asset(
                            path,
                            width: 30,
                            height: 30,
                            fit: BoxFit.cover,
                          ),
                          SizedBox(width: 10),
                          Text(path.split('/').last),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedImage = value;
                    });
                  },
                  validator: (value) => value == null ? 'Select an icon' : null,
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _saveTournament,
                  child: Text('Create Tournament'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.blue,
                    backgroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/////////////////////////////////////
///show tournament page
/////////////////////////////////////

class TournamentListPage extends StatefulWidget {
  @override
  _TournamentListPageState createState() => _TournamentListPageState();
}

class _TournamentListPageState extends State<TournamentListPage> {
  String _searchQuery = '';
  String _selectedSport = 'All';
  String _selectedRegistrationType = 'All';
  final List<String> _sports = [
    'All',
    'Football',
    'Tennis',
    'Basketball',
    'Volleyball',
  ];

  final List<String> _registrationTypes = ['All', 'Teams', 'Players'];

  void _confirmDeleteTournament(String docId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Confirm Delete'),
          content: Text('Are you sure you want to delete this tournament?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await deleteTournament(docId);
                Navigator.pop(context);
              },
              child: Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  Future<void> deleteTournament(String docId) async {
    try {
      QuerySnapshot matchesSnapshot = await FirebaseFirestore.instance
          .collection('matches')
          .where('tournamentId', isEqualTo: docId)
          .get();

      for (var match in matchesSnapshot.docs) {
        await match.reference.delete();
      }

      QuerySnapshot teamsSnapshot = await FirebaseFirestore.instance
          .collection('teams')
          .where('tournamentId', isEqualTo: docId)
          .get();

      for (var team in teamsSnapshot.docs) {
        await team.reference.delete();
      }

      QuerySnapshot playersSnapshot = await FirebaseFirestore.instance
          .collection('players')
          .where('tournamentId', isEqualTo: docId)
          .get();

      for (var player in playersSnapshot.docs) {
        await player.reference.delete();
      }

      await FirebaseFirestore.instance
          .collection('tournaments')
          .doc(docId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tournament and associated data deleted successfully!'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting tournament: $e')),
      );
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        String tempSport = _selectedSport;
        String tempRegistrationType = _selectedRegistrationType;

        return AlertDialog(
          title: Text('Filter Tournaments'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField(
                value: tempSport,
                items: _sports.map((sport) {
                  return DropdownMenuItem(
                    value: sport,
                    child: Text(sport),
                  );
                }).toList(),
                onChanged: (value) {
                  tempSport = value.toString();
                },
                decoration: InputDecoration(labelText: 'Select Sport'),
              ),
              DropdownButtonFormField(
                value: tempRegistrationType,
                items: _registrationTypes.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (value) {
                  tempRegistrationType = value.toString();
                },
                decoration: InputDecoration(labelText: 'Registration Type'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedSport = tempSport;
                  _selectedRegistrationType = tempRegistrationType;
                });
                Navigator.pop(context);
              },
              child: Text('Apply'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tournaments'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                labelText: 'Search by Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('tournaments')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text('No tournaments found.'));
                }

                var tournaments = snapshot.data!.docs.where((doc) {
                  Map<String, dynamic> data =
                      doc.data() as Map<String, dynamic>;
                  String name = data['name']?.toString().toLowerCase() ?? '';
                  String sport = data['sport']?.toString() ?? '';
                  String registrationType =
                      data['registration_type']?.toString() ?? '';

                  return name.contains(_searchQuery) &&
                      (_selectedSport == 'All' || sport == _selectedSport) &&
                      (_selectedRegistrationType == 'All' ||
                          registrationType == _selectedRegistrationType);
                }).toList();

                if (tournaments.isEmpty) {
                  return Center(
                      child: Text('No tournaments match the filters.'));
                }

                return ListView.builder(
                  itemCount: tournaments.length,
                  itemBuilder: (context, index) {
                    var doc = tournaments[index];
                    var data = doc.data() as Map<String, dynamic>;
                    return Card(
                      margin: EdgeInsets.all(8.0),
                      elevation: 4,
                      child: ListTile(
                        title: Text(
                          data['name']?.toString() ?? 'No Name',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 8),
                            Text(
                                'Sport: ${data['sport']?.toString() ?? 'N/A'}'),
                            Text('Type: ${data['type']?.toString() ?? 'N/A'}'),
                            Text(
                                'Start Date: ${data['start_date']?.toString() ?? 'N/A'}'),
                            Text(
                                'End Date: ${data['end_date']?.toString() ?? 'N/A'}'),
                            Text(
                                'Teams: ${data['teams']?.toString() ?? 'N/A'}'),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.info, color: Colors.blue),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        HomePageTO(tournamentId: doc.id),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _confirmDeleteTournament(doc.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
///////////////////////////////////////////
///tor
//////////////////////////////////////////

class MyTournamentsPage extends StatefulWidget {
  @override
  _MyTournamentsPageState createState() => _MyTournamentsPageState();
}

class _MyTournamentsPageState extends State<MyTournamentsPage> {
  String searchQuery = '';
  String _selectedSport = 'All';
  String _selectedRegistrationType = 'All';
  final List<String> _sports = [
    'All',
    'Football',
    'Tennis',
    'Basketball',
    'Volleyball'
  ];

  final List<String> _registrationTypes = ['All', 'Teams', 'Players'];

  @override
  Widget build(BuildContext context) {
    String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text('My Tournaments'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                labelText: 'Search by Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('tournaments')
                  .where(Filter.or(
                    Filter("creatorId", isEqualTo: currentUserId),
                    Filter("co_managers", arrayContains: currentUserId),
                  ))
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text('No tournaments found.'));
                }

                var tournaments = snapshot.data!.docs.where((doc) {
                  Map<String, dynamic> data =
                      doc.data() as Map<String, dynamic>;
                  String name = data['name']?.toLowerCase() ?? '';
                  String sport = data['sport'] ?? '';
                  String registrationType = data['registration_type'] ?? '';

                  return name.contains(searchQuery) &&
                      (_selectedSport == 'All' || sport == _selectedSport) &&
                      (_selectedRegistrationType == 'All' ||
                          registrationType == _selectedRegistrationType);
                }).toList();

                if (tournaments.isEmpty) {
                  return Center(
                      child: Text('No tournaments match the filters.'));
                }

                return ListView.builder(
                  itemCount: tournaments.length,
                  itemBuilder: (context, index) {
                    var doc = tournaments[index];
                    var data = doc.data() as Map<String, dynamic>;

                    return Card(
                      margin: EdgeInsets.all(8.0),
                      elevation: 4,
                      child: ListTile(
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
                              fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 8),
                            Text('Sport: ${data['sport'] ?? 'N/A'}'),
                            Text('Type: ${data['registration_type'] ?? 'N/A'}'),
                            Text('Start Date: ${data['start_date'] ?? 'N/A'}'),
                            Text('End Date: ${data['end_date'] ?? 'N/A'}'),
                            Text('Tournament System: ${data['type'] ?? 'N/A'}'),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.info, color: Colors.blue),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        HomePageTO(tournamentId: doc.id),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                _confirmDeleteTournament(doc.id);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteTournament(String docId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Confirm Delete'),
          content: Text('Are you sure you want to delete this tournament?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                FirebaseFirestore.instance
                    .collection('tournaments')
                    .doc(docId)
                    .delete();
                Navigator.pop(context);
              },
              child: Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        String tempSport = _selectedSport;
        String tempRegistrationType = _selectedRegistrationType;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Filter Tournaments'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField(
                    value: tempSport,
                    items: _sports.map((sport) {
                      return DropdownMenuItem(
                        value: sport,
                        child: Text(sport),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        tempSport = value.toString();
                      });
                    },
                    decoration: InputDecoration(labelText: 'Select Sport'),
                  ),
                  DropdownButtonFormField(
                    value: tempRegistrationType,
                    items: _registrationTypes.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        tempRegistrationType = value.toString();
                      });
                    },
                    decoration: InputDecoration(labelText: 'Registration Type'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    this.setState(() {
                      _selectedSport = tempSport;
                      _selectedRegistrationType = tempRegistrationType;
                    });
                    Navigator.pop(context);
                  },
                  child: Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

////////////////////////////////////////////////////////
///Home page for each tournament
////////////////////////////////////////////////////////

class HomePageTO extends StatefulWidget {
  final String tournamentId;
  const HomePageTO({super.key, required this.tournamentId});

  @override
  State<HomePageTO> createState() => _HomePageTOState();
}

class _HomePageTOState extends State<HomePageTO> {
  bool _isManager = false;
  bool _isPointsLeague = false;

  @override
  void initState() {
    super.initState();
    _checkTournamentDetails();
  }

  void _checkTournamentDetails() async {
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    DocumentSnapshot tournamentSnapshot = await FirebaseFirestore.instance
        .collection('tournaments')
        .doc(widget.tournamentId)
        .get();

    if (tournamentSnapshot.exists) {
      Map<String, dynamic>? data =
          tournamentSnapshot.data() as Map<String, dynamic>?;
      if (data != null) {
        String creatorId = data['creatorId'];
        List<dynamic> coManagers = data['co_managers'] ?? [];
        setState(() {
          _isManager = creatorId == currentUser.uid ||
              coManagers.contains(currentUser.uid);
          _isPointsLeague = data['type'] == 'Points League';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Page Tournament'),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Welcome to the Tournament!',
                style: TextStyle(fontSize: 20)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        DetailTournaments(tournamentId: widget.tournamentId),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.blue,
                backgroundColor: Colors.white,
              ),
              child: const Text('Show Teams'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        Drwar(tournamentId: widget.tournamentId),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.blue,
                backgroundColor: Colors.white,
              ),
              child: const Text('Setup Matches'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        TournamentMatches(tournamentId: widget.tournamentId),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.blue,
                backgroundColor: Colors.white,
              ),
              child: const Text('Edit Matches'),
            ),
            if (_isManager) ...[
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TournamentAdminsPage(
                        tournamentId: widget.tournamentId,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.blue,
                  backgroundColor: Colors.white,
                ),
                child: const Text('Manage Admins'),
              ),
            ],
            if (_isPointsLeague) ...[
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PointsLeagueStandingsPage(
                          tournamentId: widget.tournamentId),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.blue,
                  backgroundColor: Colors.white,
                ),
                child: const Text('View Standings'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////////////////////////////////

class TournamentAdminsPage extends StatefulWidget {
  final String tournamentId;

  const TournamentAdminsPage({super.key, required this.tournamentId});

  @override
  State<TournamentAdminsPage> createState() => _TournamentAdminsPageState();
}

class _TournamentAdminsPageState extends State<TournamentAdminsPage> {
  List<String> adminIds = [];
  String? managerId;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAdmins();
  }

  Future<void> _fetchAdmins() async {
    final doc = await FirebaseFirestore.instance
        .collection('tournaments')
        .doc(widget.tournamentId)
        .get();

    final data = doc.data();
    if (data != null) {
      managerId = data['managerId'] ?? data['creatorId'];
      final coManagers = List<String>.from(data['co_managers'] ?? []);
      adminIds = {managerId!, ...coManagers}.toList();
    }
    setState(() {
      isLoading = false;
    });
  }

  Future<List<Map<String, dynamic>>> _getAdminsData() async {
    if (adminIds.isEmpty) return [];

    var snapshots = await Future.wait(
      adminIds.map(
          (id) => FirebaseFirestore.instance.collection('users').doc(id).get()),
    );

    return snapshots.where((snap) => snap.exists).map((snap) {
      final data = snap.data()!;
      data['id'] = snap.id;
      return data;
    }).toList();
  }

  Future<void> _removeCoManager(String userId) async {
    if (userId == managerId) return;

    await FirebaseFirestore.instance
        .collection('tournaments')
        .doc(widget.tournamentId)
        .update({
      'co_managers': FieldValue.arrayRemove([userId]),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Co-Manager removed')),
    );

    _fetchAdmins();
  }

  Future<void> _addCoManager() async {
    String? email;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Co-Manager'),
          content: TextField(
            onChanged: (value) => email = value,
            decoration: const InputDecoration(hintText: "Enter user email"),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (email != null && email!.isNotEmpty) {
                  var userQuery = await FirebaseFirestore.instance
                      .collection('users')
                      .where('email', isEqualTo: email)
                      .get();
                  if (userQuery.docs.isNotEmpty) {
                    String userId = userQuery.docs.first.id;

                    await FirebaseFirestore.instance
                        .collection('tournaments')
                        .doc(widget.tournamentId)
                        .update({
                      'co_managers': FieldValue.arrayUnion([userId]),
                    });

                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Co-Manager added!')),
                    );

                    _fetchAdmins();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('User not found!')),
                    );
                  }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tournament Admins'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: _addCoManager,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<List<Map<String, dynamic>>>(
              future: _getAdminsData(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final admins = snapshot.data!;
                if (admins.isEmpty) {
                  return const Center(child: Text('No admins found.'));
                }

                return ListView.builder(
                  itemCount: admins.length,
                  itemBuilder: (context, index) {
                    final admin = admins[index];
                    final isManager = admin['id'] == managerId;
                    return Card(
                      margin: const EdgeInsets.all(8.0),
                      child: ListTile(
                        leading: const Icon(Icons.person),
                        title: Text(admin['name'] ?? 'Unnamed User'),
                        subtitle: Text(admin['email'] ?? 'No email'),
                        trailing: isManager
                            ? const Text('Manager')
                            : IconButton(
                                icon: const Icon(Icons.remove_circle,
                                    color: Colors.red),
                                onPressed: () => _removeCoManager(admin['id']),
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

////////////////////////////////////////////////////////////////////////////////////////////////////
class PointsLeagueStandingsPage extends StatefulWidget {
  final String tournamentId;

  const PointsLeagueStandingsPage({super.key, required this.tournamentId});

  @override
  _PointsLeagueStandingsPageState createState() =>
      _PointsLeagueStandingsPageState();
}

class _PointsLeagueStandingsPageState extends State<PointsLeagueStandingsPage> {
  late Stream<QuerySnapshot> _standingsStream;
  String? _sport;

  @override
  void initState() {
    super.initState();
    _fetchSport();
    _standingsStream = FirebaseFirestore.instance
        .collection('tournaments')
        .doc(widget.tournamentId)
        .collection('standings')
        .snapshots();
  }

  Future<void> _fetchSport() async {
    final doc = await FirebaseFirestore.instance
        .collection('tournaments')
        .doc(widget.tournamentId)
        .get();
    if (doc.exists) {
      setState(() {
        _sport = doc.data()?['sport'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('League Standings'),
        backgroundColor: Colors.blue,
      ),
      body: _sport == null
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

                bool showLossColumn =
                    !(_sport == 'Basketball' || _sport == 'Volleyball');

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
                      if (showLossColumn)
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
                        if (showLossColumn)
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
            ),
    );
  }
}

/////////////////////////////////////////////////////////////////////////////////

class DetailTournaments extends StatefulWidget {
  final String tournamentId;

  const DetailTournaments({super.key, required this.tournamentId});

  @override
  State<DetailTournaments> createState() => _DetailTournamentsState();
}

class _DetailTournamentsState extends State<DetailTournaments> {
  late Future<QuerySnapshot> _teamsFuture;

  @override
  void initState() {
    super.initState();
    _teamsFuture = FirebaseFirestore.instance
        .collection('teams')
        .where('tournamentId', isEqualTo: widget.tournamentId)
        .get();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tournament Teams'),
        backgroundColor: Colors.blue,
      ),
      body: FutureBuilder<QuerySnapshot>(
        future: _teamsFuture,
        builder: (context, teamsSnapshot) {
          if (teamsSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (teamsSnapshot.hasError) {
            return Center(child: Text('Error: ${teamsSnapshot.error}'));
          }

          if (!teamsSnapshot.hasData || teamsSnapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No teams found.'));
          }

          var teams = teamsSnapshot.data!.docs;

          return ListView.builder(
            itemCount: teams.length,
            itemBuilder: (context, index) {
              var team = teams[index].data() as Map<String, dynamic>;
              String teamId = teams[index].id;

              List<dynamic> playersNames = team['players'] ?? [];
              List<dynamic> Numbers = team['shirt_numbers'] ?? [];

              return Card(
                margin: const EdgeInsets.all(8.0),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Team: ${team['name'] ?? 'No Name'}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Coach: ${team['coach'] ?? 'Add Name of your coach'}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      Text('Number of Players: ${playersNames.length}'),
                      const SizedBox(height: 8),
                      Text('Players:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(
                          playersNames.length,
                          (i) => Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${playersNames[i]} (Numbers: ${Numbers[i] ?? 'Add Number of T-shirt'})',
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () =>
                                    _deletePlayer(teamId, playersNames[i]),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => _showAddPlayerDialog(teamId),
                        child: const Text('Add Player'),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.black,
                          backgroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () =>
                            _showEditCoachDialog(teamId, team['coach']),
                        child: const Text('Edit Coach Name'),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.black,
                          backgroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showAddPlayerDialog(String teamId) {
    String? playerName;
    String? shirtNumber;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Player'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                onChanged: (value) => playerName = value.trim(),
                decoration:
                    const InputDecoration(hintText: "Enter player name"),
              ),
              TextField(
                onChanged: (value) => shirtNumber = value.trim(),
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(hintText: "Enter shirt number"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (playerName == null || playerName!.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Player name cannot be empty')),
                  );
                  return;
                }

                int? shirtNum = int.tryParse(shirtNumber ?? '');
                if (shirtNum == null || shirtNum <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content:
                            Text('Shirt number must be a positive number')),
                  );
                  return;
                }

                await FirebaseFirestore.instance
                    .collection('teams')
                    .doc(teamId)
                    .update({
                  'players': FieldValue.arrayUnion([playerName]),
                  'shirt_numbers': FieldValue.arrayUnion([shirtNumber]),
                });

                Navigator.of(context).pop();

                setState(() {
                  _teamsFuture = FirebaseFirestore.instance
                      .collection('teams')
                      .where('tournamentId', isEqualTo: widget.tournamentId)
                      .get();
                });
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

  void _deletePlayer(String teamId, String playerName) async {
    await FirebaseFirestore.instance.collection('teams').doc(teamId).update({
      'players': FieldValue.arrayRemove([playerName]),
    });
    setState(() {
      _teamsFuture = FirebaseFirestore.instance
          .collection('teams')
          .where('tournamentId', isEqualTo: widget.tournamentId)
          .get();
    });
  }

  void _showEditCoachDialog(String teamId, String currentCoach) {
    String? coachName = currentCoach;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Coach Name'),
          content: TextField(
            onChanged: (value) => coachName = value,
            decoration: InputDecoration(
              hintText: "Enter coach's name",
              hintStyle: const TextStyle(color: Colors.grey),
              labelText: 'Coach Name',
              labelStyle: const TextStyle(color: Colors.black),
            ),
            controller: TextEditingController(text: currentCoach),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (coachName != null && coachName!.isNotEmpty) {
                  await FirebaseFirestore.instance
                      .collection('teams')
                      .doc(teamId)
                      .update({'coach': coachName});
                  Navigator.of(context).pop();
                  setState(() {
                    _teamsFuture = FirebaseFirestore.instance
                        .collection('teams')
                        .where('tournamentId', isEqualTo: widget.tournamentId)
                        .get();
                  });
                }
              },
              child: const Text('Save'),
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

//////////////////////////////////////////////////////////

class Drwar extends StatefulWidget {
  final String tournamentId;
  const Drwar({super.key, required this.tournamentId});

  @override
  State<Drwar> createState() => _DrwarState();
}

class _DrwarState extends State<Drwar> {
  late Future<Map<String, dynamic>> _tournamentDataFuture;
  bool _isGenerating = false;
  bool _matchesGenerated = false;

  @override
  void initState() {
    super.initState();
    _tournamentDataFuture = _fetchTournamentData();
    _checkMatchesGenerated();
  }

  Future<void> _checkMatchesGenerated() async {
    try {
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection('tournaments')
          .doc(widget.tournamentId)
          .get();
      if (snapshot.exists) {
        setState(() {
          _matchesGenerated = snapshot.get('matchesGenerated') ?? false;
        });
      }
    } catch (e) {
      print("Error checking matchesGenerated: $e");
    }
  }

  Future<Map<String, dynamic>> _fetchTournamentData() async {
    try {
      DocumentSnapshot tournamentSnapshot = await FirebaseFirestore.instance
          .collection('tournaments')
          .doc(widget.tournamentId)
          .get();

      if (!tournamentSnapshot.exists) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tournament not found.')));
        return {};
      }

      var tournamentData = tournamentSnapshot.data() as Map<String, dynamic>;
      QuerySnapshot teamsSnapshot = await FirebaseFirestore.instance
          .collection('teams')
          .where('tournamentId', isEqualTo: widget.tournamentId)
          .get();

      List<String> teams =
          teamsSnapshot.docs.map((doc) => doc['name'] as String).toList();

      if (teams.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('No teams found for this tournament.')));
      }

      return {
        'tournament': tournamentData,
        'teams': teams,
      };
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching tournament data: $e')));
      return {};
    }
  }

  List<Map<String, String>> _generateMatches(
      List<String> teams, String tournamentType) {
    List<Map<String, String>> matches = [];
    if (tournamentType == "Points League") {
      for (int i = 0; i < teams.length; i++) {
        for (int j = i + 1; j < teams.length; j++) {
          matches.add({
            'team1': teams[i],
            'team2': teams[j],
            'round': 'League',
          });
        }
      }
    } else if (tournamentType == "Knockout") {
      int totalTeams = teams.length;
      if (totalTeams == 16) {
        for (int i = 0; i < 8; i++) {
          matches.add({
            'team1': teams[i * 2],
            'team2': teams[i * 2 + 1],
            'round': 'Round of 16',
          });
        }
        matches.add({
          'team1': 'Winner of Match 1',
          'team2': 'Winner of Match 2',
          'round': 'Quarter-finals',
        });
        matches.add({
          'team1': 'Winner of Match 3',
          'team2': 'Winner of Match 4',
          'round': 'Quarter-finals',
        });
        matches.add({
          'team1': 'Winner of Match 5',
          'team2': 'Winner of Match 6',
          'round': 'Quarter-finals',
        });
        matches.add({
          'team1': 'Winner of Match 7',
          'team2': 'Winner of Match 8',
          'round': 'Quarter-finals',
        });
        matches.add({
          'team1': 'Winner of QF1',
          'team2': 'Winner of QF2',
          'round': 'Semi-finals',
        });
        matches.add({
          'team1': 'Winner of QF3',
          'team2': 'Winner of QF4',
          'round': 'Semi-finals',
        });
        matches.add({
          'team1': 'Winner of SF1',
          'team2': 'Winner of SF2',
          'round': 'Finals',
        });
      } else if (totalTeams == 8) {
        for (int i = 0; i < 4; i++) {
          matches.add({
            'team1': teams[i * 2],
            'team2': teams[i * 2 + 1],
            'round': 'Quarter-finals',
          });
        }
        matches.add({
          'team1': 'Winner of QF1',
          'team2': 'Winner of QF2',
          'round': 'Semi-finals',
        });
        matches.add({
          'team1': 'Winner of QF3',
          'team2': 'Winner of QF4',
          'round': 'Semi-finals',
        });
        matches.add({
          'team1': 'Winner of SF1',
          'team2': 'Winner of SF2',
          'round': 'Finals',
        });
      } else if (totalTeams == 4) {
        matches.add({
          'team1': teams[0],
          'team2': teams[1],
          'round': 'Semi-finals',
        });
        matches.add({
          'team1': teams[2],
          'team2': teams[3],
          'round': 'Semi-finals',
        });
        matches.add({
          'team1': 'Winner of SF1',
          'team2': 'Winner of SF2',
          'round': 'Finals',
        });
      } else if (totalTeams == 2) {
        matches.add({
          'team1': teams[0],
          'team2': teams[1],
          'round': 'Finals',
        });
      }
    }
    return matches;
  }

  Future<void> _saveMatches() async {
    setState(() {
      _isGenerating = true;
    });

    try {
      Map<String, dynamic> tournamentData = await _tournamentDataFuture;
      List<String> teams = tournamentData['teams'];
      String tournamentType = tournamentData['tournament']['type'];

      List<Map<String, String>> matches =
          _generateMatches(teams, tournamentType);

      if (matches.isEmpty) {
        setState(() {
          _isGenerating = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No matches could be generated.')));
        return;
      }

      WriteBatch batch = FirebaseFirestore.instance.batch();

      for (var match in matches) {
        DocumentReference matchRef =
            FirebaseFirestore.instance.collection('matches').doc();

        batch.set(matchRef, {
          'tournamentId': widget.tournamentId,
          'result': '',
          'team1': match['team1'],
          'team2': match['team2'],
          'date': '',
          'time': '',
          'round': match['round'],
        });

        batch.set(
          FirebaseFirestore.instance
              .collection('tournaments')
              .doc(widget.tournamentId)
              .collection('standings')
              .doc(match['team1']),
          _initializeTeamData(match['team1']!),
        );
        batch.set(
          FirebaseFirestore.instance
              .collection('tournaments')
              .doc(widget.tournamentId)
              .collection('standings')
              .doc(match['team2']),
          _initializeTeamData(match['team2']!),
        );
      }

      batch.update(
        FirebaseFirestore.instance
            .collection('tournaments')
            .doc(widget.tournamentId),
        {'matchesGenerated': true},
      );

      await batch.commit();

      setState(() {
        _matchesGenerated = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Matches generated successfully!')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error saving matches: $e')));
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  Map<String, dynamic> _initializeTeamData(String teamId) {
    return {
      'teamId': teamId,
      'points': 0,
      'played': 0,
      'won': 0,
      'drawn': 0,
      'lost': 0,
      'goalsFor': 0,
      'goalsAgainst': 0,
      'goalDifference': 0,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tournament Matches'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed:
                  _matchesGenerated || _isGenerating ? null : _saveMatches,
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.black,
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isGenerating
                  ? const CircularProgressIndicator()
                  : const Text('Generate Matches'),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('matches')
                  .where('tournamentId', isEqualTo: widget.tournamentId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No matches found.'));
                }

                final matches = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: matches.length,
                  itemBuilder: (context, index) {
                    var match = matches[index];
                    var team1 = match['team1'];
                    var team2 = match['team2'];
                    var date = match['date'];
                    var time = match['time'];
                    var round = match['round'];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 16),
                      child: ListTile(
                        title: Text('$team1 vs $team2'),
                        subtitle: Text(
                          'Round: ${round ?? "Not Specified"} | Date: ${date.isEmpty ? "Not Set" : date} | Time: ${time.isEmpty ? "Not Set" : time}',
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
////////////////////////////////////////////////////////////////

class TournamentMatches extends StatefulWidget {
  final String tournamentId;

  const TournamentMatches({super.key, required this.tournamentId});

  @override
  State<TournamentMatches> createState() => _TournamentMatchesState();
}

class _TournamentMatchesState extends State<TournamentMatches> {
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _fetchTournamentDates();
  }

  Future<void> _fetchTournamentDates() async {
    try {
      final tourDoc = await FirebaseFirestore.instance
          .collection('tournaments')
          .doc(widget.tournamentId)
          .get();
      setState(() {
        _startDate = DateTime.parse(tourDoc['start_date']);
        _endDate = DateTime.parse(tourDoc['end_date']);
      });
    } catch (e) {
      print("Error fetching tournament dates: $e");
    }
  }

  Future<void> _updateMatchDetails(String matchId, String team1, String team2,
      String date, String time, int? team1Goals, int? team2Goals) async {
    try {
      final matchRef =
          FirebaseFirestore.instance.collection('matches').doc(matchId);

      Map<String, dynamic> updateData = {
        'team1': team1,
        'team2': team2,
        'date': date,
        'time': time,
      };

      if (team1Goals != null && team2Goals != null) {
        updateData['result'] = '$team1Goals-$team2Goals';
      }

      await matchRef.update(updateData);

      if (team1Goals != null && team2Goals != null) {
        await _updateStandings(team1, team2, team1Goals, team2Goals);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Match details updated successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update match details: $e')),
      );
    }
  }

  Future<void> _updateStandings(
    String team1,
    String team2,
    int team1Goals,
    int team2Goals,
  ) async {
    final tourDoc = await FirebaseFirestore.instance
        .collection('tournaments')
        .doc(widget.tournamentId)
        .get();
    final sport = tourDoc['sport'] as String;

    final standingsRef = FirebaseFirestore.instance
        .collection('tournaments')
        .doc(widget.tournamentId)
        .collection('standings');
    final team1Ref = standingsRef.doc(team1);
    final team2Ref = standingsRef.doc(team2);

    int t1Points = 0, t2Points = 0;
    int t1Won = 0, t1Lost = 0, t1Drawn = 0;
    int t2Won = 0, t2Lost = 0, t2Drawn = 0;

    switch (sport) {
      case 'Football':
        if (team1Goals > team2Goals) {
          t1Points = 3;
          t1Won = 1;
          t2Lost = 1;
        } else if (team1Goals == team2Goals) {
          t1Points = 1;
          t2Points = 1;
          t1Drawn = 1;
          t2Drawn = 1;
        } else {
          t2Points = 3;
          t2Won = 1;
          t1Lost = 1;
        }
        break;

      case 'Basketball':
        if (team1Goals > team2Goals) {
          t1Points = 2;
          t1Won = 1;
          t2Points = 1;
          t2Lost = 1;
        } else {
          t2Points = 2;
          t2Won = 1;
          t1Points = 1;
          t1Lost = 1;
        }
        break;

      case 'Volleyball':
        bool team1Winner = team1Goals > team2Goals;
        int winnerSets = team1Winner ? team1Goals : team2Goals;
        int loserSets = team1Winner ? team2Goals : team1Goals;

        int winPts = (winnerSets == 3 && loserSets < 2) ? 3 : 2;
        int losePts = (loserSets == 2) ? 1 : 0;

        if (team1Winner) {
          t1Points = winPts;
          t1Won = 1;
          t2Points = losePts;
          t2Lost = 1;
        } else {
          t2Points = winPts;
          t2Won = 1;
          t1Points = losePts;
          t1Lost = 1;
        }
        break;

      default:
        throw UnimplementedError('Sport "$sport" not supported');
    }

    await team1Ref.set({
      'teamId': team1,
      'points': FieldValue.increment(t1Points),
      'played': FieldValue.increment(1),
      'won': FieldValue.increment(t1Won),
      'lost': FieldValue.increment(t1Lost),
      'drawn': FieldValue.increment(t1Drawn),
      'goalsFor': FieldValue.increment(team1Goals),
      'goalsAgainst': FieldValue.increment(team2Goals),
      'goalDifference': FieldValue.increment(team1Goals - team2Goals),
    }, SetOptions(merge: true));

    await team2Ref.set({
      'teamId': team2,
      'points': FieldValue.increment(t2Points),
      'played': FieldValue.increment(1),
      'won': FieldValue.increment(t2Won),
      'lost': FieldValue.increment(t2Lost),
      'drawn': FieldValue.increment(t2Drawn),
      'goalsFor': FieldValue.increment(team2Goals),
      'goalsAgainst': FieldValue.increment(team1Goals),
      'goalDifference': FieldValue.increment(team2Goals - team1Goals),
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tournament Matches'),
        backgroundColor: Colors.blue,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('matches')
            .where('tournamentId', isEqualTo: widget.tournamentId)
            .snapshots(),
        builder: (context, matchesSnapshot) {
          if (matchesSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (matchesSnapshot.hasError) {
            return Center(child: Text('Error: ${matchesSnapshot.error}'));
          } else if (!matchesSnapshot.hasData ||
              matchesSnapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No matches found.'));
          }

          final matches = matchesSnapshot.data!.docs;

          return ListView.builder(
            itemCount: matches.length,
            itemBuilder: (context, index) {
              var match = matches[index];
              var matchId = match.id;
              var team1 = match['team1'];
              var team2 = match['team2'];
              var date = match['date'];
              var time = match['time'];
              var result = match['result'] ?? '';

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  title: Text('$team1 vs $team2'),
                  subtitle: Text(
                      'Date: $date | Time: $time | Result: ${result.isEmpty ? "No Result" : result}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      _editMatchDetails(matchId, team1, team2, date, time);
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

  Future<void> _editMatchDetails(String matchId, String currentTeam1,
      String currentTeam2, String currentDate, String currentTime) async {
    String team1 = currentTeam1;
    String team2 = currentTeam2;

    DateTime selectedDate = DateTime.tryParse(currentDate) ?? DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();

    if (currentTime.contains(':')) {
      final parts = currentTime.split(':');
      if (parts.length == 2) {
        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);
        if (hour != null && minute != null) {
          selectedTime = TimeOfDay(hour: hour, minute: minute);
        }
      }
    }

    int? team1Goals;
    int? team2Goals;

    final details = await showDialog<List<int?>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Edit Match Details'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    decoration: const InputDecoration(labelText: 'Team 1'),
                    controller: TextEditingController(text: currentTeam1),
                    readOnly: true,
                  ),
                  TextField(
                    decoration: const InputDecoration(labelText: 'Team 2'),
                    controller: TextEditingController(text: currentTeam2),
                    readOnly: true,
                  ),
                  ListTile(
                    title: Text(
                        'Date: ${selectedDate.toLocal().toString().split(' ')[0]}'),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );
                      if (pickedDate != null) {
                        setState(() {
                          selectedDate = pickedDate;
                        });
                      }
                    },
                  ),
                  ListTile(
                    title: Text('Time: ${selectedTime.format(context)}'),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      TimeOfDay? pickedTime = await showTimePicker(
                        context: context,
                        initialTime: selectedTime,
                      );
                      if (pickedTime != null) {
                        setState(() {
                          selectedTime = pickedTime;
                        });
                      }
                    },
                  ),
                  TextField(
                    decoration:
                        const InputDecoration(labelText: 'Goals for Team 1'),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      team1Goals = value.isEmpty ? null : int.tryParse(value);
                    },
                  ),
                  TextField(
                    decoration:
                        const InputDecoration(labelText: 'Goals for Team 2'),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      team2Goals = value.isEmpty ? null : int.tryParse(value);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () async {
                    final tourDoc = await FirebaseFirestore.instance
                        .collection('tournaments')
                        .doc(widget.tournamentId)
                        .get();
                    final sport = tourDoc['sport'];

                    if ((team1Goals == null && team2Goals == null) ||
                        (team1Goals != null &&
                            team2Goals != null &&
                            team1Goals! >= 0 &&
                            team2Goals! >= 0)) {
                      if (team1Goals != null && team2Goals != null) {
                        if (sport == 'Basketball' && team1Goals == team2Goals) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Basketball matches cannot end in a draw.')),
                          );
                          return;
                        }

                        if (sport == 'Volleyball') {
                          if ((team1Goals != 3 && team2Goals != 3) ||
                              team1Goals == team2Goals) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Volleyball match must have a winner (one team must have exactly 3 sets).')),
                            );
                            return;
                          }
                        }
                      }

                      Navigator.of(context).pop([team1Goals, team2Goals]);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text(
                                'Please enter goals for both teams or leave both empty!')),
                      );
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (details != null) {
      if (_startDate != null && _endDate != null) {
        if (selectedDate.isBefore(_startDate!) ||
            selectedDate.isAfter(_endDate!)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Date must be within the tournament range!')),
          );
          return;
        }
      }

      await _updateMatchDetails(
        matchId,
        team1,
        team2,
        selectedDate.toLocal().toString().split(' ')[0],
        "${selectedTime.hour}:${selectedTime.minute.toString().padLeft(2, '0')}",
        details[0],
        details[1],
      );
    }
  }
}
