import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WorldCamApp());
}

class PublicCamera {
  const PublicCamera({
    required this.id,
    required this.name,
    required this.country,
    required this.category,
    required this.position,
    required this.sourceName,
    required this.url,
  });

  final String id;
  final String name;
  final String country;
  final String category;
  final LatLng position;
  final String sourceName;
  final String url;
}

const cameras = <PublicCamera>[
  PublicCamera(
    id: 'times-square',
    name: 'تايمز سكوير',
    country: 'الولايات المتحدة',
    category: 'مدن',
    position: LatLng(40.7580, -73.9855),
    sourceName: 'EarthCam',
    url: 'https://www.earthcam.com/usa/newyork/timessquare/?cam=tsrobo1',
  ),
  PublicCamera(
    id: 'venice',
    name: 'مدينة البندقية',
    country: 'إيطاليا',
    category: 'سياحة',
    position: LatLng(45.4408, 12.3155),
    sourceName: 'SkylineWebcams',
    url: 'https://www.skylinewebcams.com/en/webcam/italia/veneto/venezia/venice.html',
  ),
];

class WorldCamApp extends StatelessWidget {
  const WorldCamApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF081426);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'World Cam AI',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF25A7D8),
          brightness: Brightness.dark,
          surface: navy,
        ),
        scaffoldBackgroundColor: navy,
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomePage(),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  Set<String> _favorites = {};
  String _category = 'الكل';
  String _query = '';

  static const categories = ['الكل', 'مدن', 'سياحة'];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _favorites = (prefs.getStringList('favorites') ?? []).toSet());
  }

  Future<void> _toggleFavorite(String id) async {
    final next = {..._favorites};
    if (!next.add(id)) next.remove(id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', next.toList());
    if (mounted) setState(() => _favorites = next);
  }

  List<PublicCamera> get _visibleCameras {
    return cameras.where((camera) {
      final matchesCategory = _category == 'الكل' || camera.category == _category;
      final text = '${camera.name} ${camera.country}'.toLowerCase();
      return matchesCategory && text.contains(_query.toLowerCase());
    }).toList();
  }

  Future<void> _openCamera(PublicCamera camera) async {
    final uri = Uri.parse(camera.url);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح مصدر الكاميرا. تحقق من اتصال الإنترنت.')),
      );
    }
  }

  void _showCamera(PublicCamera camera) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF12243A),
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(camera.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text('${camera.country} • ${camera.category}'),
            const SizedBox(height: 8),
            Text('المصدر: ${camera.sourceName}'),
            const SizedBox(height: 8),
            const Text(
              'سيتم فتح صفحة البث العامة لدى مزوّد الخدمة. توفر البث يعتمد على المصدر نفسه.',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _openCamera(camera);
              },
              icon: const Icon(Icons.open_in_new),
              label: const Text('فتح صفحة الكاميرا'),
            ),
            TextButton.icon(
              onPressed: () => _toggleFavorite(camera.id),
              icon: Icon(_favorites.contains(camera.id) ? Icons.favorite : Icons.favorite_border),
              label: Text(_favorites.contains(camera.id) ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visibleCameras;
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('World Cam AI', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('كاميرات عامة حول العالم', style: TextStyle(fontSize: 11, color: Colors.white60)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'إعادة عرض العالم',
            onPressed: () => _mapController.move(const LatLng(25, 10), 2.2),
            icon: const Icon(Icons.public),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'ابحث عن مدينة أو دولة...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? const Icon(Icons.travel_explore)
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
                filled: true,
                fillColor: const Color(0xFF142840),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              children: categories.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            flex: 6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: FlutterMap(
                  mapController: _mapController,
                  options: const MapOptions(
                    initialCenter: LatLng(25, 10),
                    initialZoom: 2.2,
                    minZoom: 1.5,
                    maxZoom: 17,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.worldcam.ai',
                    ),
                    MarkerLayer(
                      markers: visible.map((camera) {
                        return Marker(
                          point: camera.position,
                          width: 48,
                          height: 48,
                          child: GestureDetector(
                            onTap: () => _showCamera(camera),
                            child: const Icon(Icons.location_on, color: Color(0xFFFFC857), size: 42),
                          ),
                        );
                      }).toList(),
                    ),
                    const RichAttributionWidget(
                      attributions: [TextSourceAttribution('© OpenStreetMap contributors')],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Row(
                    children: [
                      const Text('الكاميرات المتاحة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text('${visible.length} مصدر', style: const TextStyle(color: Colors.white60)),
                    ],
                  ),
                ),
                Expanded(
                  child: visible.isEmpty
                      ? const Center(child: Text('لا توجد نتائج مطابقة للبحث.'))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                          itemCount: visible.length,
                          itemBuilder: (context, index) {
                            final camera = visible[index];
                            return Card(
                              color: const Color(0xFF142840),
                              child: ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: Color(0xFF1D4965),
                                  child: Icon(Icons.videocam, color: Colors.white),
                                ),
                                title: Text(camera.name),
                                subtitle: Text('${camera.country} • ${camera.sourceName}'),
                                trailing: IconButton(
                                  onPressed: () => _toggleFavorite(camera.id),
                                  icon: Icon(
                                    _favorites.contains(camera.id) ? Icons.favorite : Icons.favorite_border,
                                    color: _favorites.contains(camera.id) ? Colors.pinkAccent : Colors.white70,
                                  ),
                                ),
                                onTap: () => _showCamera(camera),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 7),
          child: Text(
            'لا يتطلب حساباً أو بريداً إلكترونياً • مصادر عامة فقط',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.white54),
          ),
        ),
      ),
    );
  }
}
