import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart'; // For Camera
import 'package:url_launcher/url_launcher.dart'; // For Maps
import 'dart:io'; // For File handling

void main() {
  runApp(const RealEstateApp());
}

// --- 1. THEME & CONSTANTS ---
class AppColors {
  static const Color primary = Color(0xFF2E7D32); // Forest Green
  static const Color secondary = Color(0xFF81C784); // Light Green
  static const Color background = Color(0xFFF5F5F5);
  static const Color textDark = Color(0xFF212121);
  static const Color textLight = Color(0xFF757575);
  
  // Plot Status Colors
  static const Color available = Color(0xFF4CAF50); // Green
  static const Color booked = Color(0xFFFF9800);    // Orange
  static const Color sold = Color(0xFFF44336);      // Red
  static const Color blocked = Color(0xFF9E9E9E);   // Grey
}

// NOTE: Use 10.0.2.2 for Android Emulator, 127.0.0.1 for Web/Windows
const String baseUrl = 'http://127.0.0.1:8000/api'; 

// --- 2. DATA MANAGER (Singleton) ---
class DataManager {
  static final DataManager _instance = DataManager._internal();
  factory DataManager() => _instance;
  DataManager._internal();

  final ValueNotifier<String> appNameNotifier = ValueNotifier<String>("Estates Pro");
  
  // Real User Data
  String agentName = "Agent Smith";
  String agentPhone = "";
  String agentPhotoUrl = ""; 
}

class RealEstateApp extends StatelessWidget {
  const RealEstateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Real Estate App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Roboto', 
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

// --- 3. MODELS (Updated for API) ---
class Venture {
  final String id;
  final String name;
  final String location;
  final String imageUrl;
  final String status;
  final int availablePlots;
  final double lat;
  final double lng;

  Venture({
    required this.id, 
    required this.name, 
    required this.location, 
    required this.imageUrl, 
    required this.status,
    this.availablePlots = 0,
    this.lat = 17.3850,
    this.lng = 78.4867,
  });

  factory Venture.fromJson(Map<String, dynamic> json) {
    return Venture(
      id: json['id'].toString(),
      name: json['name'],
      location: json['location'],
      imageUrl: 'https://images.unsplash.com/photo-1500382017468-9049fed747ef?auto=format&fit=crop&w=1000&q=80', // Placeholder
      status: 'Open', 
      availablePlots: json['available_plots'] ?? 0,
      lat: double.tryParse(json['latitude'].toString()) ?? 17.3850,
      lng: double.tryParse(json['longitude'].toString()) ?? 78.4867,
    );
  }
}

class Plot {
  final int number;
  final String status; 
  final double size;
  final double price; 

  Plot({required this.number, required this.status, required this.size, required this.price});

  factory Plot.fromJson(Map<String, dynamic> json) {
    return Plot(
      number: json['plot_number'],
      status: json['status'] ?? 'Available',
      size: double.tryParse(json['size_sqft'].toString()) ?? 0.0,
      price: double.tryParse((json['base_price'] ?? '0').toString()) ?? 0.0,
    );
  }
}

// --- 4. LOGIN SCREEN ---
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _handleLogin() async {
    setState(() { _isLoading = true; });
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/login/'),
        body: {
          'phone_number': _mobileController.text, 
          'password': _passwordController.text,
        },
      );

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', data['token']);
        DataManager().agentPhone = _mobileController.text;

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Login Successful!"), backgroundColor: Colors.green));
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const AgentMainScaffold()));
        }
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Login Failed: ${response.body}"), backgroundColor: Colors.red));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Connection Error: $e"), backgroundColor: Colors.orange));
    }
    setState(() { _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage('https://images.unsplash.com/photo-1560518883-ce09059eeffa?ixlib=rb-4.0.3&auto=format&fit=crop&w=1000&q=80'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 450),
                child: Card(
                  elevation: 8,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.apartment, size: 64, color: AppColors.primary),
                        const SizedBox(height: 16),
                        const Text("Estates Pro", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 32),
                        TextField(controller: _mobileController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: "Mobile Number", prefixIcon: Icon(Icons.phone), border: OutlineInputBorder())),
                        const SizedBox(height: 16),
                        TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: "Password", prefixIcon: Icon(Icons.lock), border: OutlineInputBorder())),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity, height: 50,
                          child: FilledButton(
                            onPressed: _isLoading ? null : _handleLogin,
                            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                            child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("LOGIN", style: TextStyle(fontSize: 16)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- 5. MAIN SCAFFOLD ---
class AgentMainScaffold extends StatefulWidget {
  const AgentMainScaffold({super.key});

  @override
  State<AgentMainScaffold> createState() => _AgentMainScaffoldState();
}

class _AgentMainScaffoldState extends State<AgentMainScaffold> {
  int _currentIndex = 0;
  final List<Widget> _screens = [
    const AgentDashboardTab(),
    const VenturesTab(),
    const LeadsTab(),
    const ProfileTab(), 
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        indicatorColor: AppColors.secondary.withOpacity(0.5),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'Ventures'),
          NavigationDestination(icon: Icon(Icons.people_outlined), selectedIcon: Icon(Icons.people), label: 'Leads'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// --- 6. DASHBOARD (REAL STATS + CAMERA) ---
class AgentDashboardTab extends StatefulWidget {
  const AgentDashboardTab({super.key});

  @override
  State<AgentDashboardTab> createState() => _AgentDashboardTabState();
}

class _AgentDashboardTabState extends State<AgentDashboardTab> {
  XFile? _attendancePhoto;
  final ImagePicker _picker = ImagePicker();
  Map<String, dynamic> _stats = {
    "total_sales": "0",
    "commission": "0",
    "pending": "0",
    "leads": "0"
  };
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final response = await http.get(Uri.parse('$baseUrl/agent/stats/'), headers: {'Authorization': 'Token $token'});

      if (response.statusCode == 200) {
        setState(() {
          _stats = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() { _isLoading = false; });
      }
    } catch (e) {
      setState(() { _isLoading = false; });
    }
  }

  Future<void> _takeAttendance() async {
    try {
      final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
      if (photo != null) {
        setState(() { _attendancePhoto = photo; });
        if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Marked Present!"), backgroundColor: Colors.green));
      }
    } catch (e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Camera not supported on this device.")));
    }
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context, showDragHandle: true,
      builder: (context) => ListView(
        padding: const EdgeInsets.all(16), shrinkWrap: true,
        children: const [
          Text("Notifications", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          ListTile(leading: Icon(Icons.check_circle, color: Colors.green), title: Text("Booking Confirmed"), subtitle: Text("Plot #14 approved.")),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome, ${DataManager().agentName.split(' ')[0]}"),
        actions: [
          IconButton(onPressed: () => _showNotifications(context), icon: const Icon(Icons.notifications_active)),
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      _attendancePhoto == null 
                        ? const CircleAvatar(backgroundColor: Colors.orangeAccent, child: Icon(Icons.access_time, color: Colors.white))
                        : CircleAvatar(backgroundImage: FileImage(File(_attendancePhoto!.path))),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text("Attendance", style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(_attendancePhoto == null ? "Not Marked Yet" : "Present", style: TextStyle(color: _attendancePhoto == null ? Colors.red : Colors.green)),
                        ]),
                      ),
                      FilledButton.icon(
                        onPressed: _takeAttendance,
                        icon: const Icon(Icons.camera_alt, size: 16),
                        label: const Text("Check In"),
                        style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text("Performance Overview", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              
              GridView.extent(
                maxCrossAxisExtent: 200, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.5, crossAxisSpacing: 10, mainAxisSpacing: 10,
                children: [
                  StatCard(title: "Total Sales", value: _stats['total_sales'] ?? "0", color: Colors.blue),
                  StatCard(title: "Commission", value: "₹${_stats['commission'] ?? '0'}", color: Colors.green),
                  StatCard(title: "Pending", value: _stats['pending'] ?? "0", color: Colors.orange),
                  StatCard(title: "Leads", value: _stats['leads'] ?? "0", color: Colors.purple),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  const StatCard({super.key, required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withOpacity(0.3))),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(title, style: TextStyle(color: AppColors.textLight)),
      ]),
    );
  }
}

// --- 7. VENTURES TAB (REAL API) ---
class VenturesTab extends StatefulWidget {
  const VenturesTab({super.key});

  @override
  State<VenturesTab> createState() => _VenturesTabState();
}

class _VenturesTabState extends State<VenturesTab> {
  List<Venture> _ventures = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchVentures();
  }

  Future<void> _fetchVentures() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      
      final response = await http.get(
        Uri.parse('$baseUrl/inventory/ventures/'), 
        headers: {'Authorization': 'Token $token'}
      );

      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        setState(() {
          _ventures = jsonResponse.map((data) => Venture.fromJson(data)).toList();
          _isLoading = false;
        });
      } else {
        setState(() { _isLoading = false; });
      }
    } catch (e) {
      print("Error: $e");
      setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ventures")),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _ventures.length,
            itemBuilder: (context, index) {
              final venture = _ventures[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => VentureDetailsScreen(venture: venture)),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Hero(
                        tag: venture.id,
                        child: Image.network(venture.imageUrl, height: 180, width: double.infinity, fit: BoxFit.cover),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(venture.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              Text(venture.location, style: const TextStyle(color: Colors.grey)),
                            ]),
                            Chip(
                              label: Text(venture.status, style: const TextStyle(color: Colors.white)),
                              backgroundColor: AppColors.primary,
                            )
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          ),
    );
  }
}

// --- 8. VENTURE DETAILS (REAL PLOTS + MAPS) ---
class VentureDetailsScreen extends StatefulWidget {
  final Venture venture;
  const VentureDetailsScreen({super.key, required this.venture});

  @override
  State<VentureDetailsScreen> createState() => _VentureDetailsScreenState();
}

class _VentureDetailsScreenState extends State<VentureDetailsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Plot> plots = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchPlots();
  }

  Future<void> _fetchPlots() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      
      final response = await http.get(
        Uri.parse('$baseUrl/inventory/plots/'), 
        headers: {'Authorization': 'Token $token'}
      );

      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        setState(() {
          plots = jsonResponse.map((data) => Plot.fromJson(data)).toList();
          _isLoading = false;
        });
      } else {
        setState(() { _isLoading = false; });
      }
    } catch (e) {
      setState(() { _isLoading = false; });
    }
  }

  Future<void> _openMap() async {
    final googleMapsUrl = Uri.parse("https://www.google.com/maps/search/?api=1&query=${widget.venture.lat},${widget.venture.lng}");
    
    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Could not open Maps")));
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'AVAILABLE': return AppColors.available;
      case 'SOLD': return AppColors.sold;
      case 'BOOKED': return AppColors.booked;
      default: return AppColors.blocked;
    }
  }

  void _bookPlot(Plot plot) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Plot ${plot.number}"),
        content: Text("Price: ₹${plot.price}\nSize: ${plot.size} Sq.Ft\nStatus: ${plot.status}"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close")),
          if (plot.status.toUpperCase() == 'AVAILABLE')
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => BookingFormScreen(plot: plot, ventureId: widget.venture.id))
                );
              },
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text("Book Now"),
            )
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _legendItem("Available", AppColors.available),
          const SizedBox(width: 15),
          _legendItem("Sold", AppColors.sold),
          const SizedBox(width: 15),
          _legendItem("Booked", AppColors.booked),
        ],
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(children: [
      Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(widget.venture.name),
              background: Hero(tag: widget.venture.id, child: Image.network(widget.venture.imageUrl, fit: BoxFit.cover)),
            ),
          ),
          SliverPersistentHeader(
            delegate: _SliverAppBarDelegate(
              TabBar(
                controller: _tabController,
                labelColor: AppColors.primary,
                unselectedLabelColor: Colors.grey,
                indicatorColor: AppColors.primary,
                tabs: const [Tab(text: "Layout"), Tab(text: "Documents"), Tab(text: "Map")],
              ),
            ),
            pinned: true,
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            Column(
              children: [
                _buildLegend(),
                Expanded(
                  child: _isLoading 
                    ? const Center(child: CircularProgressIndicator()) 
                    : InteractiveViewer(
                        constrained: false, 
                        boundaryMargin: const EdgeInsets.all(200),
                        minScale: 0.1,
                        maxScale: 4.0,
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          width: 1000, 
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 10,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                            ),
                            itemCount: plots.length,
                            itemBuilder: (context, index) {
                              final plot = plots[index];
                              return GestureDetector(
                                onTap: () => _bookPlot(plot),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(plot.status),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: Colors.white, width: 2),
                                    boxShadow: const [BoxShadow(blurRadius: 1, color: Colors.black26)],
                                  ),
                                  child: Center(
                                    child: Text("${plot.number}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                ),
              ],
            ),
            // Documents Tab
            ListView(padding: const EdgeInsets.all(16), children: const [
              Card(child: ListTile(leading: Icon(Icons.picture_as_pdf, color: Colors.red), title: Text("Master Plan Approval"), trailing: Icon(Icons.download))),
              Card(child: ListTile(leading: Icon(Icons.picture_as_pdf, color: Colors.red), title: Text("RERA Certificate"), trailing: Icon(Icons.download))),
            ]),
            // Map Tab
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_on, size: 80, color: Colors.red),
                  const SizedBox(height: 20),
                  Text("Location: ${widget.venture.location}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _openMap,
                    style: FilledButton.styleFrom(backgroundColor: Colors.blue),
                    icon: const Icon(Icons.map),
                    label: const Text("Open in Google Maps"),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// --- 9. BOOKING FORM ---
class BookingFormScreen extends StatefulWidget {
  final Plot plot;
  final String ventureId;
  const BookingFormScreen({super.key, required this.plot, required this.ventureId});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String _paymentMode = 'Card';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Book Plot ${widget.plot.number}")),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Customer Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextFormField(decoration: const InputDecoration(labelText: "Full Name", border: OutlineInputBorder()), validator: (val) => val!.isEmpty ? 'Required' : null),
                  const SizedBox(height: 16),
                  TextFormField(decoration: const InputDecoration(labelText: "Mobile Number", border: OutlineInputBorder()), keyboardType: TextInputType.phone, validator: (val) => val!.length < 10 ? 'Invalid Number' : null),
                  const SizedBox(height: 24),
                  Card(
                    color: Colors.grey[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(children: [
                        const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text("Initial Payment"), Text("₹50,000")]),
                        const Divider(),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Total", style: TextStyle(fontWeight: FontWeight.bold)), Text("₹${widget.plot.price}", style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary))]),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text("Payment Mode"),
                  Row(children: [
                    Radio(value: 'Card', groupValue: _paymentMode, onChanged: (val) => setState(() => _paymentMode = val.toString())), const Text("Card"),
                    Radio(value: 'Cash', groupValue: _paymentMode, onChanged: (val) => setState(() => _paymentMode = val.toString())), const Text("Cash"),
                    Radio(value: 'UPI', groupValue: _paymentMode, onChanged: (val) => setState(() => _paymentMode = val.toString())), const Text("UPI"),
                  ]),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          // TODO: Call your Django Booking API here
                          showDialog(context: context, builder: (ctx) => AlertDialog(
                            title: const Text("Success!"), content: const Text("Plot blocked successfully."), actions: [TextButton(onPressed: () {Navigator.pop(ctx); Navigator.pop(context, true);}, child: const Text("OK"))]
                          ));
                        }
                      },
                      child: const Text("CONFIRM BOOKING"),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- 10. LEADS TAB (REAL API) ---
class LeadsTab extends StatefulWidget {
  const LeadsTab({super.key});

  @override
  State<LeadsTab> createState() => _LeadsTabState();
}

class _LeadsTabState extends State<LeadsTab> {
  List<dynamic> _leads = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchLeads();
  }

  Future<void> _fetchLeads() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final response = await http.get(Uri.parse('$baseUrl/leads/'), headers: {'Authorization': 'Token $token'});

      if (response.statusCode == 200) {
        setState(() {
          _leads = json.decode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() { _isLoading = false; });
      }
    } catch (e) {
      setState(() { _isLoading = false; });
    }
  }

  void _addNewLead() {
    String name = "", phone = "";
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text("Add New Lead"),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(decoration: const InputDecoration(labelText: "Client Name"), onChanged: (val) => name = val),
        TextField(decoration: const InputDecoration(labelText: "Phone"), keyboardType: TextInputType.phone, onChanged: (val) => phone = val),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
        FilledButton(onPressed: () async {
          if(name.isNotEmpty && phone.isNotEmpty) {
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Adding Lead...")));

            SharedPreferences prefs = await SharedPreferences.getInstance();
            String? token = prefs.getString('auth_token');
            try {
              await http.post(
                Uri.parse('$baseUrl/leads/'),
                headers: {'Authorization': 'Token $token'},
                body: {'name': name, 'phone': phone, 'status': 'New'}
              );
              _fetchLeads(); // Refresh list
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Failed to add lead")));
            }
          }
        }, child: const Text("Add"))
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Leads")),
      floatingActionButton: FloatingActionButton(onPressed: _addNewLead, backgroundColor: AppColors.primary, child: const Icon(Icons.add, color: Colors.white)),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _leads.isEmpty 
          ? const Center(child: Text("No leads yet. Tap + to add one!"))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _leads.length,
              separatorBuilder: (ctx, i) => const Divider(),
              itemBuilder: (context, index) {
                final lead = _leads[index];
                return ListTile(
                  leading: CircleAvatar(child: Text(lead['name'][0].toString().toUpperCase())),
                  title: Text(lead['name']),
                  subtitle: Text(lead['phone']),
                  trailing: Chip(label: Text(lead['status'] ?? 'New'), backgroundColor: Colors.blue[50]),
                );
              },
            ),
    );
  }
}

// --- 11. PROFILE TAB (REAL EDITING) ---
class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  
  void _editProfile() {
    String newName = DataManager().agentName;
    String newPhone = DataManager().agentPhone;
    
    showDialog(
      context: context, 
      builder: (ctx) => AlertDialog(
        title: const Text("Edit Profile"), 
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(initialValue: newName, decoration: const InputDecoration(labelText: "Name"), onChanged: (val) => newName = val),
            const SizedBox(height: 10),
            TextFormField(initialValue: newPhone, decoration: const InputDecoration(labelText: "Phone"), onChanged: (val) => newPhone = val),
          ]
        ),
        actions: [
          TextButton(onPressed: ()=>Navigator.pop(ctx), child: const Text("Cancel")),
          FilledButton(
            onPressed: () async {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              String? token = prefs.getString('auth_token');
              final response = await http.patch(
                Uri.parse('$baseUrl/users/profile/'),
                headers: {'Authorization': 'Token $token'},
                body: {'name': newName, 'phone': newPhone}
              );
              
              if (response.statusCode == 200) {
                setState(() {
                  DataManager().agentName = newName;
                  DataManager().agentPhone = newPhone;
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profile Updated")));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Update Failed")));
              }
            }, 
            child: const Text("Save")
          )
        ]
      )
    );
  }

  void _changePassword() {
     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password change requires OTP verification (Coming Next)")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Column(children: [
                  const CircleAvatar(radius: 50, backgroundColor: AppColors.secondary, child: Icon(Icons.person, size: 50, color: Colors.white)),
                  const SizedBox(height: 10),
                  Text(DataManager().agentName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  Text(DataManager().agentPhone, style: const TextStyle(color: Colors.grey)),
                ]),
              ),
              const SizedBox(height: 30),
              Card(child: Column(children: [
                ListTile(leading: const Icon(Icons.edit, color: Colors.blue), title: const Text("Edit Profile"), onTap: _editProfile),
                const Divider(height: 1),
                ListTile(leading: const Icon(Icons.lock, color: Colors.orange), title: const Text("Change Password"), onTap: _changePassword),
              ])),
              const SizedBox(height: 20),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.red[50], foregroundColor: Colors.red),
                onPressed: () async {
                  SharedPreferences prefs = await SharedPreferences.getInstance();
                  await prefs.clear();
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const LoginScreen()));
                },
                icon: const Icon(Icons.logout), label: const Text("Logout")
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  _SliverAppBarDelegate(this._tabBar);
  @override double get minExtent => _tabBar.preferredSize.height;
  @override double get maxExtent => _tabBar.preferredSize.height;
  @override Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => Container(color: Colors.white, child: _tabBar);
  @override bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}