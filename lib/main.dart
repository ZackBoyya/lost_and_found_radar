import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(LostFoundRadarApp());
}

enum ItemStatus { lost, found }

class Item {
  final String id;
  final String name;
  final String category;
  final String description;
  final String location;
  final DateTime timestamp;
  final ItemStatus status;
  final String? imagePath; // add this

  Item({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.location,
    required this.timestamp,
    required this.status,
    this.imagePath,
  });
}

class Repo {
  Repo._();
  static final Repo _i = Repo._();
  factory Repo() => _i;

  final ValueNotifier<List<Item>> items = ValueNotifier<List<Item>>([]);
  void add(Item i) => items.value = [...items.value, i];
  void remove(String id) =>
      items.value = items.value.where((e) => e.id != id).toList();
  void clear() => items.value = [];
}

class LostFoundRadarApp extends StatelessWidget {
  const LostFoundRadarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lost&Found Radar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Color(0xFFF2F4FF),
        appBarTheme: AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.transparent,
          iconTheme: IconThemeData(color: Colors.black87),
          titleTextStyle: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      home: SplashScreen(),
    );
  }
}

/* ------------------ Splash ------------------ */
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 800), () {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => HomeScreen()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Figma: full purple background + white logo + tagline
      body: Container(
        color: Color(0xFF5F00FF),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // stylized radar icon
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.18),
                    width: 8,
                  ),
                ),
                child: Center(
                  child: Icon(Icons.radar, color: Colors.white, size: 64),
                ),
              ),
              SizedBox(height: 22),
              Text(
                'Lost&Found Radar',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Connecting lost items\nwith their owners',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ------------------ Home Dashboard ------------------ */
class HomeScreen extends StatelessWidget {
  final repo = Repo();

  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Color(0xFFEFF1FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.radar, color: Color(0xFF5F00FF)),
            ),
            SizedBox(width: 10),
            Text(
              'Lost&Found Radar',
              style: TextStyle(color: Color(0xFF1E2A3A)),
            ),
          ],
        ),
        toolbarHeight: 70,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8),
        child: Column(
          children: [
            // Welcome card area
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 18, horizontal: 16),
              decoration: BoxDecoration(
                color: Color(0xFFF6F7FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    'Welcome Back!',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'How can we help you today?',
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
            SizedBox(height: 18),

            // Big option cards (Report Lost, Report Found, Browse)
            Expanded(
              child: ListView(
                physics: BouncingScrollPhysics(),
                children: [
                  _BigTile(
                    icon: Icons.report,
                    accent: Colors.redAccent,
                    title: 'Report Lost Item',
                    subtitle:
                        'Lost something? Let others know what you\'re looking for',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ReportFormScreen(status: ItemStatus.lost),
                      ),
                    ),
                  ),
                  SizedBox(height: 14),
                  _BigTile(
                    icon: Icons.check_circle,
                    accent: Colors.green,
                    title: 'Report Found Item',
                    subtitle: 'Found something? Help reunite it with its owner',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ReportFormScreen(status: ItemStatus.found),
                      ),
                    ),
                  ),
                  SizedBox(height: 14),
                  _BigTile(
                    icon: Icons.search,
                    accent: Colors.indigo,
                    title: 'Browse Items',
                    subtitle: 'Search through reported lost and found items',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => BrowseScreen()),
                    ),
                  ),
                ],
              ),
            ),

            // counts
            ValueListenableBuilder<List<Item>>(
              valueListenable: repo.items,
              builder: (_, list, __) {
                final lost = list
                    .where((e) => e.status == ItemStatus.lost)
                    .length;
                final found = list
                    .where((e) => e.status == ItemStatus.found)
                    .length;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _SmallStat(
                      label: 'Lost',
                      count: lost,
                      color: Colors.redAccent,
                    ),
                    _SmallStat(
                      label: 'Found',
                      count: found,
                      color: Colors.green,
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade200,
                        foregroundColor: Colors.black87,
                      ),
                      onPressed: () {
                        repo.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Demo data cleared')),
                        );
                      },
                      icon: Icon(Icons.delete, size: 18),
                      label: Text('Clear Demo'),
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class _BigTile extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _BigTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: accent.withOpacity(0.12),
              child: Icon(icon, color: accent, size: 28),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.black54),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 18, color: Colors.black26),
          ],
        ),
      ),
    );
  }
}

class _SmallStat extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  const _SmallStat({
    required this.label,
    required this.count,
    required this.color,
  });
  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: Colors.white,
      avatar: CircleAvatar(
        backgroundColor: color.withOpacity(0.12),
        child: Text('$count', style: TextStyle(color: color)),
      ),
      label: Text(label),
      elevation: 2,
    );
  }
}

/* ------------------ Report Form ------------------ */
class ReportFormScreen extends StatefulWidget {
  final ItemStatus status;
  const ReportFormScreen({super.key, required this.status});

  @override
  _ReportFormScreenState createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _form = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _desc = TextEditingController();

  String? _selectedCategory;
  String? _selectedLocation;

  String? _foundStatus = "have_item";
  // IMAGE PICKER
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  final List<String> categories = [
    "Electronics",
    "Wallet / Purse",
    "Keys",
    "Student ID",
    "Stationery",
    "Clothing",
    "Bags",
    "Other",
  ];

  final List<String> locations = [
    "Library",
    "Cafeteria",
    "Lecture Hall",
    "Lab Building",
    "Hostel Area",
    "Parking Area",
    "Sports Complex",
    "Administration Block",
    "Other",
  ];

  final repo = Repo();

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;

    final item = Item(
      id: Uuid().v4(),
      name: _name.text.trim(),
      category: _selectedCategory ?? "Misc",
      description: _desc.text.trim(),
      location: _selectedLocation ?? "Unknown",
      timestamp: DateTime.now(),
      status: widget.status,
      imagePath: _imageFile?.path,
    );

    repo.add(item);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          widget.status == ItemStatus.found
              ? "Found Item Submitted"
              : "Lost Item Submitted",
        ),
        content: Text("Your report has been successfully submitted."),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  // Open gallery
  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  // Open camera
  Future<void> _takePhoto() async {
    final XFile? taken = await _picker.pickImage(source: ImageSource.camera);

    if (taken != null) {
      setState(() => _imageFile = File(taken.path));
    }
  }

  InputDecoration _inputStyle(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Color(0xFFF2F4FF),
      border: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(12),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isFound = widget.status == ItemStatus.found;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(color: Colors.black87),
        title: Text(
          isFound ? "Report Found Item" : "Report Lost Item",
          style: TextStyle(color: Colors.black87),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Container(
          padding: EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: Offset(0, 6),
              ),
            ],
          ),

          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── Form Title ────────────────────────────────────────────
                Text(
                  isFound ? "Report Found Item" : "Report Lost Item",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                if (isFound)
                  Padding(
                    padding: EdgeInsets.only(top: 4, bottom: 16),
                    child: Text(
                      "Help reunite this item with its owner",
                      style: TextStyle(color: Colors.black54),
                    ),
                  )
                else
                  Padding(
                    padding: EdgeInsets.only(top: 4, bottom: 16),
                    child: Text(
                      "Fill in the details to help others identify your lost item",
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),

                // ─── Item Name ───────────────────────────────────────────────
                TextFormField(
                  controller: _name,
                  decoration: _inputStyle("Item Name *"),
                  validator: (v) => v!.trim().isEmpty ? "Required field" : null,
                ),
                SizedBox(height: 14),

                // ─── Category Dropdown ──────────────────────────────────────
                DropdownButtonFormField<String>(
                  decoration: _inputStyle("Category *"),
                  initialValue: _selectedCategory,
                  items: categories
                      .map(
                        (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedCategory = v),
                  validator: (v) =>
                      v == null ? "Please select a category" : null,
                ),
                SizedBox(height: 14),

                // ─── Description ────────────────────────────────────────────
                TextFormField(
                  controller: _desc,
                  maxLines: 3,
                  decoration: _inputStyle("Description"),
                ),
                SizedBox(height: 14),

                // ─── Location Dropdown ──────────────────────────────────────
                DropdownButtonFormField<String>(
                  decoration: _inputStyle(
                    isFound
                        ? "Where did you find this item? *"
                        : "Last Seen Location *",
                  ),
                  initialValue: _selectedLocation,
                  items: locations
                      .map(
                        (loc) => DropdownMenuItem(value: loc, child: Text(loc)),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedLocation = v),
                  validator: (v) =>
                      v == null ? "Please select a location" : null,
                ),
                SizedBox(height: 18),

                // ─── RADIO BUTTONS (FOUND ITEMS ONLY) ───────────────────────
                if (isFound) ...[
                  Text(
                    "Is the item currently with you or handed to office? *",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  SizedBox(height: 6),

                  RadioListTile(
                    value: "have_item",
                    groupValue: _foundStatus,
                    onChanged: (val) =>
                        setState(() => _foundStatus = val as String),
                    title: Text("I currently have the item"),
                    activeColor: Colors.green,
                  ),

                  RadioListTile(
                    value: "handed_office",
                    groupValue: _foundStatus,
                    onChanged: (val) =>
                        setState(() => _foundStatus = val as String),
                    title: Text("Handed to office/security"),
                    activeColor: Colors.green,
                  ),

                  SizedBox(height: 8),
                ],

                // ─── Upload Placeholder ─────────────────────────────────────
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Upload Photo",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 8),

                    GestureDetector(
                      onTap: () => _pickImage(),
                      child: Container(
                        width: double.infinity,
                        height: 140,
                        decoration: BoxDecoration(
                          color: Color(0xFFF2F4FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: _imageFile == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.upload,
                                    size: 42,
                                    color: Colors.grey.shade500,
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    "Click to upload photo",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _imageFile!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                      ),
                    ),

                    TextButton.icon(
                      onPressed: _takePhoto,
                      icon: Icon(Icons.camera_alt),
                      label: Text("Take Photo"),
                    ),
                  ],
                ),

                SizedBox(height: 20),

                // ─── Submit Button ──────────────────────────────────────────
                ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isFound ? Colors.green : Colors.redAccent,
                    minimumSize: Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isFound
                        ? "Submit Found Item Report"
                        : "Submit Lost Item Report",
                    style: TextStyle(fontSize: 16, color: Colors.white),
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

/* ------------------ Browse Screen ------------------ */
class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  _BrowseScreenState createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final repo = Repo();
  String query = '';
  ItemStatus? filter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: BackButton(), title: Text('Browse Items')),
      body: Padding(
        padding: EdgeInsets.all(14),
        child: Column(
          children: [
            // Search + chips row
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search items...',
                      prefixIcon: Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 0,
                        horizontal: 12,
                      ),
                    ),
                    onChanged: (v) => setState(() => query = v),
                  ),
                ),
                SizedBox(width: 10),
                IconButton(
                  onPressed: () => repo.items.notifyListeners(),
                  icon: Icon(Icons.refresh),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              children: [
                ChoiceChip(
                  label: Text('All'),
                  selected: filter == null,
                  onSelected: (_) => setState(() => filter = null),
                ),
                SizedBox(width: 8),
                ChoiceChip(
                  label: Text('Lost'),
                  selected: filter == ItemStatus.lost,
                  onSelected: (_) => setState(() => filter = ItemStatus.lost),
                ),
                SizedBox(width: 8),
                ChoiceChip(
                  label: Text('Found'),
                  selected: filter == ItemStatus.found,
                  onSelected: (_) => setState(() => filter = ItemStatus.found),
                ),
              ],
            ),
            SizedBox(height: 14),

            Expanded(
              child: Column(
                children: [
                  ValueListenableBuilder<List<Item>>(
                    valueListenable: repo.items,
                    builder: (_, list, __) {
                      final filtered = _applyFilter(list);
                      if (filtered.isEmpty) {
                        return Container(
                          height: 180,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 8,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.inbox,
                                  size: 44,
                                  color: Colors.grey.shade400,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'No items found',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Try adjusting your search or filters',
                                  style: TextStyle(color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return Expanded(
                        child: ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => Divider(height: 0),
                          itemBuilder: (_, idx) {
                            final it =
                                filtered[filtered.length -
                                    1 -
                                    idx]; // newest first
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: it.status == ItemStatus.lost
                                    ? Colors.redAccent.withOpacity(0.12)
                                    : Colors.green.withOpacity(0.12),
                                child: Icon(
                                  it.status == ItemStatus.lost
                                      ? Icons.report
                                      : Icons.check_circle,
                                  color: it.status == ItemStatus.lost
                                      ? Colors.redAccent
                                      : Colors.green,
                                ),
                              ),
                              title: Text(
                                it.name,
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text('${it.category} • ${it.location}'),
                              trailing: Text(_timeAgo(it.timestamp)),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailScreen(item: it),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Item> _applyFilter(List<Item> list) {
    var out = list;
    if (filter != null) {
      out = out.where((e) => e.status == filter).toList();
    }
    if (query.trim().isNotEmpty) {
      final q = query.toLowerCase();
      out = out
          .where(
            (e) =>
                e.name.toLowerCase().contains(q) ||
                e.category.toLowerCase().contains(q) ||
                e.location.toLowerCase().contains(q),
          )
          .toList();
    }
    return out;
  }

  String _timeAgo(DateTime dt) {
    final d = DateTime.now().difference(dt);
    if (d.inMinutes < 1) return 'now';
    if (d.inHours < 1) return '${d.inMinutes}m';
    if (d.inDays < 1) return '${d.inHours}h';
    return '${d.inDays}d';
  }
}

/* ------------------ Detail Screen ------------------ */
class DetailScreen extends StatelessWidget {
  final Item item;
  const DetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: BackButton(), title: Text('Item Details')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: Offset(0, 8),
              ),
            ],
          ),
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: item.status == ItemStatus.lost
                        ? Colors.redAccent.withOpacity(0.12)
                        : Colors.green.withOpacity(0.12),
                    child: Icon(
                      item.status == ItemStatus.lost
                          ? Icons.report
                          : Icons.check_circle,
                      color: item.status == ItemStatus.lost
                          ? Colors.redAccent
                          : Colors.green,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Chip(
                    label: Text(
                      item.status == ItemStatus.lost ? 'LOST' : 'FOUND',
                      style: TextStyle(
                        color: item.status == ItemStatus.lost
                            ? Colors.redAccent
                            : Colors.green,
                      ),
                    ),
                    backgroundColor: Colors.grey.shade100,
                  ),
                ],
              ),
              SizedBox(height: 12),

              // DISPLAY UPLOADED IMAGE IF AVAILABLE
              if (item.imagePath != null && item.imagePath!.isNotEmpty) ...[
                Text(
                  'Item Photo:',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                SizedBox(height: 8),
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 6,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(item.imagePath!),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.shade200,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.broken_image,
                                size: 50,
                                color: Colors.grey.shade400,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Unable to load image',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(height: 12),
              ],

              Text(
                'Category: ${item.category}',
                style: TextStyle(color: Colors.black87),
              ),
              SizedBox(height: 6),
              Text(
                'Location: ${item.location}',
                style: TextStyle(color: Colors.black87),
              ),
              SizedBox(height: 6),
              Text(
                'Reported: ${item.timestamp.toLocal()}',
                style: TextStyle(color: Colors.black54),
              ),
              SizedBox(height: 12),
              Text(
                'Description',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 6),
              Text(
                item.description.isEmpty
                    ? '(no description)'
                    : item.description,
              ),
              Spacer(),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: Text('Contact Reporter (Demo)'),
                            content: Text(
                              'In the full app, you would see contact instructions or in-app messaging here.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text('Close'),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: Icon(Icons.message, color: Colors.white),
                      label: Text(
                        'Contact Reporter',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        minimumSize: Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  IconButton(
                    onPressed: () {
                      Repo().remove(item.id);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Item removed (demo)')),
                      );
                    },
                    icon: Icon(Icons.delete_forever),
                    color: Colors.redAccent,
                    iconSize: 28,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
