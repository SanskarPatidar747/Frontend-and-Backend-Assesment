import 'package:flutter/material.dart';
import 'dart:convert';
import '../../models/note.dart';
import '../../providers/auth_provider.dart';
import '../../providers/note_provider.dart';
import '../../theme/app_theme.dart'; 
import 'add_note_screen.dart';
import 'image_preview_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NoteProvider _noteProvider = NoteProvider();
  final AuthProvider _authProvider = AuthProvider();
  final _searchController = TextEditingController();
  
  String? _selectedColor; 

  @override
  void initState() {
    super.initState();
    _loadNotes();
    _noteProvider.addListener(_onNoteProviderChange);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _noteProvider.removeListener(_onNoteProviderChange);
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }
  
  void _onNoteProviderChange() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _loadNotes() async {
    final user = _authProvider.currentUser;
    if (user != null) {
      await _noteProvider.fetchNotes(user.userId);
    }
  }

  void _onSearchChanged() {
    final user = _authProvider.currentUser;
    if (user != null) {
      final value = _searchController.text;
      if (value.isEmpty) {
        _noteProvider.clearFilter();
        setState(() => _selectedColor = null);
      } else {
        _noteProvider.searchNotes(user.userId, value);
        setState(() => _selectedColor = null);
      }
    }
  }

  void _handleFilterByColor(String colorTag) async {
    final user = _authProvider.currentUser;
    if (user != null) {
      if (_selectedColor == colorTag) {
        _selectedColor = null;
        _noteProvider.clearFilter();
        await _loadNotes(); 
      } else {
        _selectedColor = colorTag;
        _searchController.clear();
        _noteProvider.startFiltering(); 
        await _noteProvider.filterByColor(user.userId, colorTag);
      }
      setState(() {}); 
    }
  }

  void _handleLogout() {
    _authProvider.logout();
    Navigator.of(context).pushReplacementNamed('/login');
  }

  // --- UI COMPONENTS ---
  
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0),
      margin: const EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search notes...',
          hintStyle: TextStyle(color: Colors.grey[500]),
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () {
                    _searchController.clear();
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildColorFilterRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: ColorTags.colors.map((colorMap) {
          final colorName = colorMap['name'].toString();
          final color = colorMap['color'] as Color;
          final isSelected = _selectedColor == colorName;
          
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: FilterChip(
              label: Text(colorName, 
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w500,
                )),
              backgroundColor: color.withOpacity(0.2), 
              selectedColor: color, 
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: isSelected ? color : Colors.transparent, width: 1.5),
              ),
              selected: isSelected,
              onSelected: (_) => _handleFilterByColor(colorName),
              showCheckmark: isSelected, 
              checkmarkColor: Colors.white,
            ),
          );
        }).toList(),
      ),
    );
  }

  // --- PERFECTED NOTE CARD: Circular image top-left, title top-right ---
  Widget _buildNoteCard(Note note) { 
    final cardColor = ColorTags.getColor(note.colorTag).withOpacity(0.95);
    const double circularImageRadius = 25.0; // Fixed circular profile photo size
    
    return GestureDetector(
      onTap: () {
        Navigator.of(context)
            .push(
          MaterialPageRoute(
            builder: (context) => AddNoteScreen(note: note),
          ),
        ).then((_) {
          _loadNotes();
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. FIXED: Profile Row - Circular Image (TOP-LEFT) + Title (TOP-RIGHT)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Circular Image - FIXED TOP-LEFT
                Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: GestureDetector(
                    onTap: note.imageBase64 != null
                        ? () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ImagePreviewScreen(
                                  imageBase64: note.imageBase64!,
                                  heroTag: 'note-image-${note.id}',
                                ),
                              ),
                            );
                          }
                        : null,
                    child: Hero(
                      tag: note.imageBase64 != null ? 'note-image-${note.id}' : 'no-image',
                      child: CircleAvatar(
                        radius: circularImageRadius,
                        backgroundColor: Colors.white.withOpacity(0.8),
                        backgroundImage: note.imageBase64 != null
                            ? MemoryImage(base64Decode(note.imageBase64!))
                            : null,
                        onBackgroundImageError: (exception, stackTrace) => const Icon(
                          Icons.person, 
                          size: 30, 
                          color: Colors.black54,
                        ),
                        child: note.imageBase64 == null
                            ? const Icon(Icons.note_alt, color: Colors.black54, size: 28)
                            : null,
                      ),
                    ),
                  ),
                ),
                
                // Main Heading - FIXED TOP-RIGHT
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2.0),
                    child: Text(
                      note.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // 2. Scrollable Description (Main Content)
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 8.0), 
                child: Text(
                  note.description,
                  style: const TextStyle(
                    fontSize: 14.5, 
                    height: 1.4,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
            
            // 3. Edit Button - Bottom Right
            Align(
              alignment: Alignment.bottomRight,
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context)
                      .push(
                    MaterialPageRoute(
                      builder: (context) => AddNoteScreen(note: note),
                    ),
                  ).then((_) => _loadNotes());
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit, size: 15, color: Colors.black87),
                      SizedBox(width: 4),
                      Text(
                        'Edit', 
                        style: TextStyle(
                          fontSize: 12, 
                          color: Colors.black87, 
                          fontWeight: FontWeight.w600
                        )
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 600 ? 3 : 2;
    final cardAspectRatio = screenWidth / 2 < 200 ? 0.90 : 0.80; 

    return ListenableBuilder(
      listenable: _noteProvider,
      builder: (context, _) {
        final noteList = _noteProvider.notes;
        final isLoading = _noteProvider.isLoading;
        final error = _noteProvider.error;

        return WillPopScope(
          onWillPop: () async => false,
          child: Scaffold(
            backgroundColor: const Color(0xFFF7F7F7), 
            appBar: AppBar(
              title: const Text('My Notes', style: TextStyle(fontWeight: FontWeight.w700)),
              backgroundColor: const Color(0xFFF7F7F7),
              foregroundColor: Colors.black,
              elevation: 0,
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout, size: 24),
                  onPressed: _handleLogout,
                ),
              ],
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSearchBar(),
                      _buildColorFilterRow(),
                    ],
                  ),
                ),
                
                // Main Note List / Loading / Error
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : noteList.isEmpty
                          ? Center(
                              child: Text(
                                error ?? 'No notes yet. Create one!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey[600], fontSize: 16),
                              ),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.all(16),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                mainAxisSpacing: 16, 
                                crossAxisSpacing: 16,
                                childAspectRatio: cardAspectRatio, 
                              ),
                              itemCount: noteList.length,
                              itemBuilder: (context, index) {
                                final note = noteList[index];
                                return _buildNoteCard(note); 
                              },
                            ),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton(
              backgroundColor: Colors.black,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AddNoteScreen(),
                  ),
                ).then((_) {
                  _loadNotes(); 
                });
              },
              child: const Icon(Icons.add, color: Colors.white, size: 28),
            ),
          ),
        );
      },
    );
  }
}
