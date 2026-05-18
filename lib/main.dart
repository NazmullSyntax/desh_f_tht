import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(DeshExplorerApp(prefs: prefs));
}

class DeshExplorerApp extends StatelessWidget {
  final SharedPreferences prefs;
  const DeshExplorerApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DeshExplorer - Ultimate Bangladesh Travel Guide',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFFE85D04),
        scaffoldBackgroundColor: Colors.white,
        fontFamily: GoogleFonts.poppins().fontFamily,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFE85D04),
          secondary: Color(0xFFF48C06),
          tertiary: Color(0xFFDC2F02),
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFFE85D04),
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFFE85D04),
        scaffoldBackgroundColor: const Color(0xFF121212),
        fontFamily: GoogleFonts.poppins().fontFamily,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE85D04),
          secondary: Color(0xFFF48C06),
          tertiary: Color(0xFFDC2F02),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF121212),
          foregroundColor: Color(0xFFE85D04),
        ),
        cardTheme: CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      themeMode: ThemeMode.system,
      home: prefs.getBool('isLoggedIn') == true ? const HomeScreen() : const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _isLoading = false;

  Future<void> _handleAuth() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields'), backgroundColor: Colors.red),
      );
      return;
    }

    if (!_isLogin && _nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userEmail', _emailController.text);
    await prefs.setString('userName', _isLogin ? _emailController.text.split('@')[0] : _nameController.text);
    await prefs.setInt('loyaltyPoints', 150);

    setState(() => _isLoading = false);

    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE85D04), Color(0xFFDC2F02), Color(0xFF9C27B0)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 900),
                    builder: (context, value, child) {
                      return Transform.scale(scale: value, child: child);
                    },
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.explore, size: 50, color: Color(0xFFE85D04)),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'DeshExplorer',
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _isLogin ? 'Welcome Back!' : 'Create Account',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 40),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        if (!_isLogin)
                          TextField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Full Name',
                              prefixIcon: Icon(Icons.person),
                              border: OutlineInputBorder(),
                            ),
                          ),
                        if (!_isLogin) const SizedBox(height: 16),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock),
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 24),
                        _isLoading
                            ? const CircularProgressIndicator(color: Color(0xFFE85D04))
                            : ElevatedButton(
                                onPressed: _handleAuth,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFE85D04),
                                  minimumSize: const Size(double.infinity, 50),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: Text(
                                  _isLogin ? 'Login' : 'Sign Up',
                                  style: const TextStyle(fontSize: 16, color: Colors.white),
                                ),
                              ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () => setState(() => _isLogin = !_isLogin),
                          child: Text(
                            _isLogin ? "Don't have an account? Sign Up" : 'Already have an account? Login',
                            style: const TextStyle(color: Color(0xFFE85D04)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _userName = 'Traveler';
  int _points = 150;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('userName') ?? 'Traveler';
      _points = prefs.getInt('loyaltyPoints') ?? 150;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _buildHomeContent(),
      const AllDistrictsScreen(),
      const TripPlannerScreen(),
      const BudgetCalculatorScreen(),
      ProfileScreen(onLogout: _handleLogout),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFFE85D04),
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explore'),
            BottomNavigationBarItem(icon: Icon(Icons.trip_origin), label: 'Planner'),
            BottomNavigationBarItem(icon: Icon(Icons.calculate), label: 'Budget'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    final featuredDistricts = BangladeshData.allDistricts.take(6).toList();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 250,
          floating: false,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFE85D04), Color(0xFFDC2F02), Color(0xFF9C27B0)],
                ),
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Icon(Icons.explore, size: 140, color: Colors.white24),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Hello, $_userName! 👋',
                              style: GoogleFonts.poppins(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.star, size: 16, color: Colors.amber),
                                  const SizedBox(width: 4),
                                  Text('$_points pts', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Discover the beauty of Bangladesh 🇧🇩', style: TextStyle(color: Colors.white.withOpacity(0.9))),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                          child: const Text('✨ 64 Districts ✨ 1000+ Spots', style: TextStyle(color: Colors.white, fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          title: Text('DeshExplorer', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(blurRadius: 10, color: Colors.black54)])),
          centerTitle: true,
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchBar(),
                const SizedBox(height: 20),
                _buildQuickActions(),
                const SizedBox(height: 24),
                _buildSectionHeader('🔥 Trending Destinations', 'View All'),
                const SizedBox(height: 16),
                _buildTrendingDestinations(featuredDistricts),
                const SizedBox(height: 24),
                _buildSectionHeader('💡 Travel Tips', null),
                const SizedBox(height: 16),
                _buildTravelTips(),
                const SizedBox(height: 24),
                _buildSectionHeader('🎉 Featured Offers', null),
                const SizedBox(height: 16),
                _buildTravelDeals(),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))]),
      child: const TextField(
        decoration: InputDecoration(
          hintText: '🔍 Search district or activity...',
          prefixIcon: Icon(Icons.search, color: Color(0xFFE85D04)),
          suffixIcon: Icon(Icons.mic, color: Color(0xFFE85D04)),
          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(30)), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildActionButton(Icons.flight_takeoff, 'Flights', () {}),
        _buildActionButton(Icons.hotel, 'Hotels', () {}),
        _buildActionButton(Icons.train, 'Trains', () {}),
        _buildActionButton(Icons.directions_bus, 'Buses', () {}),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFE85D04).withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
            child: Icon(icon, color: const Color(0xFFE85D04), size: 24),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildTrendingDestinations(List<Map<String, dynamic>> destinations) {
    return SizedBox(
      height: 250,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: destinations.length,
        itemBuilder: (context, index) {
          final dest = destinations[index];
          return GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PlaceDetailsScreen(place: dest, districtName: dest['name']))),
            child: Container(
              width: 200,
              margin: const EdgeInsets.only(right: 16),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 130,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(dest['color1']), Color(dest['color2'])]),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      child: Stack(
                        children: [
                          Center(child: Text(dest['emoji'], style: const TextStyle(fontSize: 60))),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(20)),
                              child: Row(children: [const Icon(Icons.star, size: 12, color: Colors.amber), const SizedBox(width: 4), Text(dest['rating'].toString(), style: const TextStyle(color: Colors.white, fontSize: 11))]),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(dest['name'], style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Row(children: [const Icon(Icons.location_on, size: 12, color: Colors.grey), const SizedBox(width: 4), Expanded(child: Text(dest['division'], style: const TextStyle(fontSize: 11, color: Colors.grey), overflow: TextOverflow.ellipsis))]),
                          const SizedBox(height: 4),
                          Text(dest['entryFee'], style: const TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTravelTips() {
    final tips = [
      {'icon': '🚌', 'title': 'Transport', 'desc': 'Buses, trains, launches available', 'color': 0xFF2196F3},
      {'icon': '💰', 'title': 'Budget', 'desc': 'Affordable travel tips for every plan', 'color': 0xFF4CAF50},
      {'icon': '☀️', 'title': 'Season', 'desc': 'Best time is Oct to Mar', 'color': 0xFFFF9800},
      {'icon': '🍛', 'title': 'Food', 'desc': 'Try local street cuisine', 'color': 0xFFE91E63},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, childAspectRatio: 0.9, crossAxisSpacing: 10, mainAxisSpacing: 10),
      itemCount: tips.length,
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Color(tips[index]['color'] as int).withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(tips[index]['icon'] as String, style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 6),
              Text(tips[index]['title'] as String, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 11), textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text(tips[index]['desc'] as String, style: const TextStyle(fontSize: 9, color: Colors.grey), textAlign: TextAlign.center),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTravelDeals() {
    final deals = [
      {'title': '50% OFF', 'desc': 'Hotel bookings at Cox\'s Bazar', 'icon': '🏨', 'color': 0xFFE85D04},
      {'title': '₹500 OFF', 'desc': 'Flight discounts on domestic routes', 'icon': '✈️', 'color': 0xFF2196F3},
      {'title': 'Free Breakfast', 'desc': 'Selected retreats in Sylhet', 'icon': '🍳', 'color': 0xFFFF9800},
    ];

    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: deals.length,
        itemBuilder: (context, index) {
          return Container(
            width: 180,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(deals[index]['color'] as int), Color(deals[index]['color'] as int).withOpacity(0.7)]),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [Text(deals[index]['icon'] as String, style: const TextStyle(fontSize: 24)), const Spacer(), Text(deals[index]['title'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14))]),
                  const SizedBox(height: 8),
                  Text(deals[index]['desc'] as String, style: const TextStyle(color: Colors.white, fontSize: 11)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, String? action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
        if (action != null)
          TextButton(onPressed: () => setState(() => _currentIndex = 1), child: Text(action, style: const TextStyle(color: Color(0xFFE85D04)))),
      ],
    );
  }

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
    }
  }
}

class AllDistrictsScreen extends StatefulWidget {
  const AllDistrictsScreen({super.key});

  @override
  State<AllDistrictsScreen> createState() => _AllDistrictsScreenState();
}

class _AllDistrictsScreenState extends State<AllDistrictsScreen> {
  String _searchQuery = '';
  String _selectedDivision = 'All';
  String _sortBy = 'name';
  bool _isGridView = true;

  final List<String> _divisions = ['All', 'Dhaka', 'Chittagong', 'Sylhet', 'Rajshahi', 'Khulna', 'Barisal', 'Rangpur', 'Mymensingh'];

  List<Map<String, dynamic>> get _filteredDistricts {
    var filtered = List<Map<String, dynamic>>.from(BangladeshData.allDistricts);
    if (_selectedDivision != 'All') filtered = filtered.where((d) => d['division'] == _selectedDivision).toList();
    if (_searchQuery.isNotEmpty) filtered = filtered.where((d) => d['name'].toLowerCase().contains(_searchQuery.toLowerCase()) || d['division'].toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    if (_sortBy == 'rating') filtered.sort((a, b) => (b['rating'] as double).compareTo(a['rating'] as double));
    else if (_sortBy == 'places') filtered.sort((a, b) => (b['places'] as int).compareTo(a['places'] as int));
    else filtered.sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('🇧🇩 Explore Bangladesh', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(icon: Icon(_isGridView ? Icons.list : Icons.grid_view), onPressed: () => setState(() => _isGridView = !_isGridView)),
          PopupMenuButton<String>(
            onSelected: (value) => setState(() => _sortBy = value),
            itemBuilder: (context) => const [PopupMenuItem(value: 'name', child: Text('Sort by Name')), PopupMenuItem(value: 'rating', child: Text('Sort by Rating')), PopupMenuItem(value: 'places', child: Text('Sort by Popularity'))],
            icon: const Icon(Icons.sort, color: Colors.black87),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 10)]),
                  child: TextField(onChanged: (value) => setState(() => _searchQuery = value), decoration: const InputDecoration(hintText: '🔍 Search districts...', prefixIcon: Icon(Icons.search, color: Color(0xFFE85D04)), border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(30)), borderSide: BorderSide.none), filled: true, fillColor: Colors.white)),
                ),
              ),
            ]),
          ),
          SizedBox(
            height: 45,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _divisions.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(_divisions[index]),
                    selected: _selectedDivision == _divisions[index],
                    onSelected: (_) => setState(() => _selectedDivision = _divisions[index]),
                    selectedColor: const Color(0xFFE85D04),
                    labelStyle: TextStyle(color: _selectedDivision == _divisions[index] ? Colors.white : Colors.black, fontWeight: FontWeight.w500),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _isGridView ? _buildGrid() : _buildList()),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85),
      itemCount: _filteredDistricts.length,
      itemBuilder: (context, index) {
        final district = _filteredDistricts[index];
        return GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PlaceDetailsScreen(place: district, districtName: district['name']))),
          child: Hero(
            tag: district['name'],
            child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 10)]),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(district['color1']), Color(district['color2'])]))),
                    Positioned.fill(child: Align(alignment: Alignment.center, child: Text(district['emoji'], style: const TextStyle(fontSize: 70)))),
                    Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.transparent, Colors.black.withOpacity(0.75)], begin: Alignment.topCenter, end: Alignment.bottomCenter))),
                    Positioned(
                      bottom: 12,
                      left: 12,
                      right: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(district['name'], style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Row(children: [const Icon(Icons.location_on, size: 12, color: Colors.white70), const SizedBox(width: 4), Expanded(child: Text(district['division'], style: const TextStyle(color: Colors.white70, fontSize: 11), overflow: TextOverflow.ellipsis))]),
                          const SizedBox(height: 4),
                          Row(children: [Text('${district['places']}+ spots', style: const TextStyle(color: Color(0xFFE85D04), fontSize: 11, fontWeight: FontWeight.bold)), const Spacer(), const Icon(Icons.star, size: 10, color: Colors.amber), const SizedBox(width: 2), Text(district['rating'].toString(), style: const TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold))]),
                        ],
                      ),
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

  Widget _buildList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredDistricts.length,
      itemBuilder: (context, index) {
        final district = _filteredDistricts[index];
        return GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => PlaceDetailsScreen(place: district, districtName: district['name']))),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5)], color: Colors.white),
            child: ListTile(
              leading: Container(width: 50, height: 50, decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(district['color1']), Color(district['color2'])]), borderRadius: BorderRadius.circular(12)), child: Center(child: Text(district['emoji'], style: const TextStyle(fontSize: 28)))),
              title: Text(district['name'], style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              subtitle: Text('${district['division']} • ${district['places']} places • ${district['entryFee']}'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.star, size: 14, color: Colors.amber), const SizedBox(width: 4), Text(district['rating'].toString(), style: const TextStyle(fontWeight: FontWeight.bold))]),
            ),
          ),
        );
      },
    );
  }
}

class PlaceDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> place;
  final String districtName;

  const PlaceDetailsScreen({super.key, required this.place, required this.districtName});

  @override
  Widget build(BuildContext context) {
    final destinations = BangladeshData.getDestinationPlaces(districtName);
    final transportOptions = BangladeshData.getTransportOptions(districtName);
    final accommodations = BangladeshData.getAccommodations(districtName);
    final restaurants = BangladeshData.getNearbyRestaurants(districtName);

    return Scaffold(
      appBar: AppBar(title: Text(districtName, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)), backgroundColor: Colors.white, elevation: 0, foregroundColor: const Color(0xFFE85D04)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 240,
              width: double.infinity,
              decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(place['color1']), Color(place['color2'])]), borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30))),
              child: Stack(children: [Center(child: Text(place['emoji'], style: const TextStyle(fontSize: 120))), Positioned(bottom: 20, left: 20, right: 20, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(place['name'], style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)), const SizedBox(height: 8), Row(children: const [Icon(Icons.location_on, color: Colors.white70, size: 16), SizedBox(width: 6), Text('Location details', style: TextStyle(color: Colors.white70))])]))]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [RatingBarIndicator(rating: place['rating'] as double, itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber), itemSize: 20), const SizedBox(width: 8), Text(place['rating'].toString(), style: const TextStyle(fontWeight: FontWeight.bold))]),
                const SizedBox(height: 14),
                Text('About', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(place['description'], style: const TextStyle(height: 1.5)),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_buildInfoChip('Entry', place['entryFee']), _buildInfoChip('Hours', place['openingHours']), _buildInfoChip('Best', place['bestTime'])]),
                const SizedBox(height: 24),
                _buildSectionTitle('Top Attractions'),
                const SizedBox(height: 12),
                _buildIconList(destinations),
                const SizedBox(height: 24),
                _buildSectionTitle('Transport Options'),
                const SizedBox(height: 12),
                ...transportOptions.map((item) => _buildDetailCard(item['mode']!, item['description']!, trailing: item['price']!)).toList(),
                const SizedBox(height: 24),
                _buildSectionTitle('Accommodations'),
                const SizedBox(height: 12),
                ...accommodations.map((item) => _buildDetailCard(item['type']!, item['features']!, trailing: item['price']!)).toList(),
                const SizedBox(height: 24),
                _buildSectionTitle('Nearby Restaurants'),
                const SizedBox(height: 12),
                ...restaurants.map((item) => _buildDetailCard(item['name']!, '${item['cuisine']} • ${item['specialty']}', trailing: item['price']!)).toList(),
                const SizedBox(height: 24),
                Center(child: ElevatedButton.icon(icon: const Icon(Icons.map), label: const Text('Open Nearby Map'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE85D04)), onPressed: () => _launchMap(districtName))),
                const SizedBox(height: 24),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(15)),
        child: Column(children: [Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)), const SizedBox(height: 4), Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))]),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold));
  }

  Widget _buildIconList(List<String> items) {
    return SizedBox(
      height: 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          return Container(
            width: 140,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(20)),
            child: Text(items[index], style: const TextStyle(fontSize: 12, height: 1.4)),
          );
        },
      ),
    );
  }

  Widget _buildDetailCard(String title, String subtitle, {String? trailing}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(18)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.check_circle, color: Color(0xFFE85D04), size: 20),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.black54))])),
        if (trailing != null) Text(trailing, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFE85D04))),
      ]),
    );
  }

  Future<void> _launchMap(String district) async {
    final uri = Uri.parse('https://www.google.com/maps/search/${Uri.encodeComponent(district)}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class TripPlannerScreen extends StatefulWidget {
  const TripPlannerScreen({super.key});

  @override
  State<TripPlannerScreen> createState() => _TripPlannerScreenState();
}

class _TripPlannerScreenState extends State<TripPlannerScreen> {
  final _tripController = TextEditingController();
  final _trips = <String>[];

  void _addTrip() {
    final text = _tripController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _trips.add(text);
    });
    _tripController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Trip Planner', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _tripController,
              decoration: InputDecoration(
                hintText: 'Add a new trip plan',
                prefixIcon: const Icon(Icons.add_location, color: Color(0xFFE85D04)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send, color: Color(0xFFE85D04)),
                  onPressed: _addTrip,
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _trips.isEmpty
                  ? Center(child: Text('No trips planned yet', style: GoogleFonts.poppins(color: Colors.grey)))
                  : ListView.separated(
                      itemCount: _trips.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        return Dismissible(
                          key: ValueKey(_trips[index]),
                          direction: DismissDirection.endToStart,
                          onDismissed: (_) {
                            setState(() {
                              _trips.removeAt(index);
                            });
                          },
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.all(Radius.circular(15)),
                            ),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.12), blurRadius: 8)],
                            ),
                            child: Text(_trips[index], style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class BudgetCalculatorScreen extends StatefulWidget {
  const BudgetCalculatorScreen({super.key});

  @override
  State<BudgetCalculatorScreen> createState() => _BudgetCalculatorScreenState();
}

class _BudgetCalculatorScreenState extends State<BudgetCalculatorScreen> {
  final _daysController = TextEditingController();
  final _dailyController = TextEditingController();
  double _result = 0;

  void _calculateBudget() {
    final days = int.tryParse(_daysController.text) ?? 0;
    final daily = double.tryParse(_dailyController.text) ?? 0;
    setState(() => _result = days * daily);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Budget Calculator', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)), backgroundColor: Colors.white, elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Plan your budget', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(controller: _daysController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Number of days', border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)))),
          const SizedBox(height: 16),
          TextField(controller: _dailyController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Daily budget (₹)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)))),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _calculateBudget, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE85D04), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Text('Calculate Budget')))),
          const SizedBox(height: 24),
          Text('Estimated total', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Container(width: double.infinity, padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)]), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('₹${_result.toStringAsFixed(0)}', style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.bold, color: const Color(0xFFE85D04))), const SizedBox(height: 8), const Text('Your trip cost estimate based on entered duration and daily budget.', style: TextStyle(color: Colors.black54))])),
        ]),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  final Future<void> Function() onLogout;
  const ProfileScreen({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SharedPreferences>(
      future: SharedPreferences.getInstance(),
      builder: (context, snapshot) {
        final prefs = snapshot.data;
        final name = prefs?.getString('userName') ?? 'Traveler';
        final email = prefs?.getString('userEmail') ?? 'traveler@example.com';
        final points = prefs?.getInt('loyaltyPoints') ?? 150;
        return Scaffold(
          appBar: AppBar(title: Text('Profile', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)), backgroundColor: Colors.white, elevation: 0),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Container(width: double.infinity, padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 12)]), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Welcome back,', style: TextStyle(color: Colors.grey.shade700)), const SizedBox(height: 8), Text(name, style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold)), const SizedBox(height: 16), Row(children: [const Icon(Icons.email, color: Color(0xFFE85D04)), const SizedBox(width: 8), Text(email, style: const TextStyle(fontSize: 14))]), const SizedBox(height: 16), Row(children: [const Icon(Icons.star, color: Colors.amber), const SizedBox(width: 8), Text('$points points', style: GoogleFonts.poppins(fontWeight: FontWeight.bold))])])),
              const SizedBox(height: 24),
              Expanded(child: ListView(children: [_buildProfileTile(Icons.history, 'Travel History', 'View your past trips'), _buildProfileTile(Icons.favorite, 'Saved Destinations', 'Your favorites list'), _buildProfileTile(Icons.settings, 'Settings', 'App preferences'), const SizedBox(height: 24), ElevatedButton(onPressed: onLogout, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE85D04), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Text('Log Out')))])),
            ]),
          ),
        );
      },
    );
  }

  Widget _buildProfileTile(IconData icon, String title, String subtitle) {
    return Container(margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 10)]), child: ListTile(leading: Icon(icon, color: const Color(0xFFE85D04)), title: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)), subtitle: Text(subtitle), trailing: const Icon(Icons.arrow_forward_ios, size: 16)));
  }
}

class BangladeshData {
  static final List<Map<String, dynamic>> allDistricts = [
    {'name': 'Cox\'s Bazar', 'division': 'Chittagong', 'places': 25, 'emoji': '🏖️', 'color1': 0xFF00BCD4, 'color2': 0xFF006064, 'description': 'World\'s longest natural sea beach.', 'entryFee': 'Free', 'openingHours': '24/7', 'bestTime': 'Oct-Mar', 'rating': 4.9},
    {'name': 'Sundarbans', 'division': 'Khulna', 'places': 18, 'emoji': '🐅', 'color1': 0xFF4CAF50, 'color2': 0xFF1B5E20, 'description': 'Largest mangrove forest with wildlife.', 'entryFee': '₹500-1000', 'openingHours': '8AM-4PM', 'bestTime': 'Oct-Mar', 'rating': 4.9},
    {'name': 'Sylhet', 'division': 'Sylhet', 'places': 30, 'emoji': '🍃', 'color1': 0xFF8BC34A, 'color2': 0xFF33691E, 'description': 'Tea gardens, waterfalls and spiritual sites.', 'entryFee': '₹100-400', 'openingHours': '8AM-6PM', 'bestTime': 'Oct-Mar', 'rating': 4.8},
    {'name': 'Bandarban', 'division': 'Chittagong', 'places': 22, 'emoji': '⛰️', 'color1': 0xFF795548, 'color2': 0xFF3E2723, 'description': 'Hill district with waterfalls and landscapes.', 'entryFee': '₹150-500', 'openingHours': '8AM-5PM', 'bestTime': 'Nov-Feb', 'rating': 4.8},
    {'name': 'Dhaka', 'division': 'Dhaka', 'places': 35, 'emoji': '🏛️', 'color1': 0xFFE85D04, 'color2': 0xFFBF360C, 'description': 'Capital city with rich history and culture.', 'entryFee': '₹100-500', 'openingHours': '9AM-6PM', 'bestTime': 'Nov-Feb', 'rating': 4.5},
    {'name': 'Rajshahi', 'division': 'Rajshahi', 'places': 22, 'emoji': '🥭', 'color1': 0xFFFF9800, 'color2': 0xFFE65100, 'description': 'Silk city and mango capital.', 'entryFee': '₹100-500', 'openingHours': '9AM-5PM', 'bestTime': 'Oct-Mar', 'rating': 4.5},
    {'name': 'Khulna', 'division': 'Khulna', 'places': 25, 'emoji': '🌲', 'color1': 0xFF8BC34A, 'color2': 0xFF33691E, 'description': 'Gateway to Sundarbans and historic sites.', 'entryFee': '₹100-500', 'openingHours': '8AM-6PM', 'bestTime': 'Oct-Mar', 'rating': 4.6},
    {'name': 'Kuakata', 'division': 'Barisal', 'places': 15, 'emoji': '🌅', 'color1': 0xFFFF9800, 'color2': 0xFFE65100, 'description': 'Sunrise and sunset beach destination.', 'entryFee': 'Free', 'openingHours': '24/7', 'bestTime': 'Oct-Mar', 'rating': 4.7},
  ];

  static List<String> getDestinationPlaces(String districtName) {
    final destinations = {
      'Cox\'s Bazar': ['Laboni Beach', 'Himchari', 'Inani Beach', 'St. Martin Island'],
      'Sundarbans': ['Tiger Point', 'Hiron Point', 'Dublar Char', 'Mangrove Trails'],
      'Sylhet': ['Jaflong', 'Ratargul', 'Bisnakandi', 'Madhabkunda'],
      'Bandarban': ['Boga Lake', 'Nilgiri', 'Buddha Dhatu Jadi', 'Nafakhum'],
      'Dhaka': ['Ahsan Manzil', 'Lalbagh Fort', 'National Parliament', 'New Market'],
    };
    return destinations[districtName] ?? ['Main City Center', 'Local Market', 'Park', 'Temple'];
  }

  static List<Map<String, String>> getTransportOptions(String districtName) {
    return [
      {'mode': '✈️ By Air', 'description': 'Domestic flights from Dhaka to nearby city', 'price': '₹3,000 - ₹8,000'},
      {'mode': '🚂 By Train', 'description': 'Inter-city trains available', 'price': '₹400 - ₹1,500'},
      {'mode': '🚌 By Bus', 'description': 'AC and non-AC buses run daily', 'price': '₹500 - ₹2,000'},
    ];
  }

  static List<Map<String, String>> getAccommodations(String districtName) {
    return [
      {'type': 'Budget Hotel', 'features': 'Clean room, WiFi included', 'price': '₹800 - ₹1,500'},
      {'type': 'Midrange Hotel', 'features': 'AC room, breakfast included', 'price': '₹1,500 - ₹3,500'},
      {'type': 'Luxury Resort', 'features': 'Pool, sea view, spa', 'price': '₹3,500 - ₹12,000'},
    ];
  }

  static List<Map<String, String>> getNearbyRestaurants(String districtName) {
    return [
      {'name': 'Local Bistro', 'cuisine': 'Bangladeshi', 'specialty': 'Traditional curry', 'price': '₹200-500'},
      {'name': 'Sea View Café', 'cuisine': 'Seafood', 'specialty': 'Fresh catch', 'price': '₹500-900'},
    ];
  }
}
