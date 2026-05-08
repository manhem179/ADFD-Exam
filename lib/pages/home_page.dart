import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../services/place_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Place>> _futurePlaces;
  final PlaceService _placeService = PlaceService();
  String? _diagnosticMessage;

  @override
  void initState() {
    super.initState();
    _futurePlaces = _placeService.getAllPlaces();
  }

  void _retryPlaces() {
    setState(() {
      _futurePlaces = _placeService.getAllPlaces();
      _diagnosticMessage = null;
    });
  }

  Future<void> _openApi() async {
    const url = 'http://localhost:8080/api/places';
    try {
      await launchUrlString(url);
    } catch (e) {
      setState(() {
        _diagnosticMessage = 'Could not open URL: $e';
      });
    }
  }

  Future<void> _runDiagnostics() async {
    setState(() {
      _diagnosticMessage = 'Checking...';
    });
    final res = await _placeService.diagnoseServer();
    setState(() {
      _diagnosticMessage = res;
    });
  }

  Future<void> _showTokenDialog() async {
    final controller = TextEditingController(text: _placeService.authToken ?? '');
    final token = await showDialog<String?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('API Token'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter token (no "Bearer ")'),
          obscureText: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(controller.text), child: const Text('Save')),
        ],
      ),
    );

    if (token != null) {
      _placeService.setAuthToken(token.trim().isEmpty ? null : token.trim());
      setState(() {
        _diagnosticMessage = token.trim().isEmpty ? 'Token cleared' : 'Token saved (will be used for next request)';
        _futurePlaces = _placeService.getAllPlaces();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF7C3AED), Color(0xFF8B5CF6)],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Text(
                        'Hi Guy!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Where are you going now?',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildSearchBar(),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: _buildCategoryTabs(),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: const Text(
                'Popular Destinations',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _buildPopularDestinations(),
          ),
        ],
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FloatingActionButton.extended(
            onPressed: () {},
            label: const Text('HOME'),
            icon: const Icon(Icons.home),
            backgroundColor: const Color(0xFF7C3AED),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search your destination',
          prefixIcon: const Icon(Icons.search, color: Color(0xFF7C3AED)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildCategoryButton('Hotels', Icons.hotel),
        _buildCategoryButton('Flights', Icons.flight),
        _buildCategoryButton('All', Icons.category),
      ],
    );
  }

  Widget _buildCategoryButton(String label, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF7C3AED), size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildPopularDestinations() {
    return FutureBuilder<List<Place>>(
      future: _futurePlaces,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            height: 200,
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                Text('Error: ${snapshot.error}', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _retryPlaces,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                    ElevatedButton.icon(
                      onPressed: _openApi,
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open API'),
                    ),
                    ElevatedButton.icon(
                      onPressed: _runDiagnostics,
                      icon: const Icon(Icons.search),
                      label: const Text('Diagnostics'),
                    ),
                        ElevatedButton.icon(
                          onPressed: _showTokenDialog,
                          icon: const Icon(Icons.vpn_key),
                          label: const Text('Set Token'),
                        ),
                  ],
                ),
                if (_diagnosticMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _diagnosticMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
                if (_placeService.authToken != null && _placeService.authToken!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Token configured: ' + (_placeService.authToken!.length > 4 ? '••••' + _placeService.authToken!.substring(_placeService.authToken!.length - 4) : '••••'),
                    style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                  ),
                ],
              ],
            ),
          );
        }

        final places = snapshot.data ?? [];
        if (places.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Text('No destinations available'),
          );
        }

        return SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: places.length,
            itemBuilder: (context, index) {
              return _buildDestinationCard(places[index]);
            },
          ),
        );
      },
    );
  }

  Widget _buildDestinationCard(Place place) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: place.image.isNotEmpty
                ? Image.network(
                    place.image,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.image, size: 32),
                      );
                    },
                  )
                : Container(
                    color: Colors.grey[300],
                    child: const Icon(Icons.image, size: 32),
                  ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
              padding: const EdgeInsets.all(12),
              child: Text(
                place.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () {},
              child: Icon(
                place.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: Colors.red,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
