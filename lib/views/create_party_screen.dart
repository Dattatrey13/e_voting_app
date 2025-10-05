import 'package:flutter/material.dart';
import '../models/party_model.dart';
import '../services/vote_service.dart';
// import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../core/constants/app_colors.dart';
import '../widgets/custom_button.dart';

class CreatePartyScreen extends StatefulWidget {
  const CreatePartyScreen({Key? key}) : super(key: key);

  @override
  State<CreatePartyScreen> createState() => _CreatePartyScreenState();
}

class _CreatePartyScreenState extends State<CreatePartyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _symbolController = TextEditingController();
  final _descriptionController = TextEditingController();

  Color _selectedColor = AppColors.primary;
  String? _imagePath;
  bool _isEditMode = false;
  String? _editingPartyId;

  final List<Color> _availableColors = [
    const Color(0xFF3B82F6),
    const Color(0xFF10B981),
    const Color(0xFFF59E0B),
    const Color(0xFFEF4444),
    const Color(0xFF8B5CF6),
    const Color(0xFFEC4899),
    const Color(0xFF14B8A6),
    const Color(0xFFF97316),
  ];

  // Small curated emoji palette for easy selection (includes multi-codepoint emoji)
  final List<String> _emojiOptions = [
    '🌟', '🤝', '🗳️', '🏆', '🎯', '🔥', '💫', '🌈', '🕊️', '✊', '🎉', '⭐️', '👥', '🏛️', '🛡️','✌️'
  ];
  bool _showAllEmojis = false;

  void _createParty() {
    if (_formKey.currentState!.validate()) {
      final party = PartyModel(
        id: _isEditMode && _editingPartyId != null
            ? _editingPartyId!
            : DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        symbol: _symbolController.text.trim(),
        imagePath: _imagePath,
        description: _descriptionController.text.trim(),
        color: _selectedColor,
      );

      if (_isEditMode) {
        VoteService.updateParty(party);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Party updated'), backgroundColor: AppColors.success));
        Navigator.pop(context, true);
      } else {
        VoteService.addParty(party);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Party created successfully!'), backgroundColor: AppColors.success));
        Navigator.pop(context, true);
      }
    }
  }

  // Future<void> _pickImage() async {
  // Future<void> _pickImage() async {
  //   final picker = ImagePicker();
  //   final XFile? file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
  //   if (file != null) {
  //     setState(() {
  //       _imagePath = file.path;
  //       // if user picks image, clear symbol
  //       _symbolController.text = '';
  //     });
  //   }
  // }

  void _maybeLoadEditingParty() {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args.containsKey('party')) {
      final PartyModel p = args['party'] as PartyModel;
      _isEditMode = true;
      _editingPartyId = p.id;
      _nameController.text = p.name;
      _symbolController.text = p.symbol;
      _descriptionController.text = p.description;
      _selectedColor = p.color;
      _imagePath = p.imagePath;
    } else if (args is PartyModel) {
      // backward compatibility: direct PartyModel passed
      final p = args;
      _isEditMode = true;
      _editingPartyId = p.id;
      _nameController.text = p.name;
      _symbolController.text = p.symbol;
      _descriptionController.text = p.description;
      _selectedColor = p.color;
      _imagePath = p.imagePath;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _symbolController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isEditMode) _maybeLoadEditingParty();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Party' : 'Create New Party'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF0F9FF), Color(0xFFE0E7FF)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Party Details',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 24),

                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Party Name',
                            hintText: 'Enter party name',
                            prefixIcon: Icon(Icons.group),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter party name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        TextFormField(
                          controller: _symbolController,
                          decoration: const InputDecoration(
                            labelText: 'Party Symbol (Emoji)',
                            hintText: '🌟',
                            prefixIcon: Icon(Icons.emoji_emotions),
                          ),
                          // Do not restrict length: emojis can be multi-codepoint sequences
                          validator: (value) {
                            // If user picked an image, symbol is optional
                            final hasImage = _imagePath != null && _imagePath!.isNotEmpty;
                            if (!hasImage && (value == null || value.trim().isEmpty)) {
                              return 'Please enter party symbol or pick an image';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        // Emoji picker: show one row by default with "Show more"
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: (_showAllEmojis ? _emojiOptions : _emojiOptions.take(4)).map((e) {
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _symbolController.text = e;
                                  // Clear image if selecting emoji
                                  _imagePath = null;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: _symbolController.text == e ? _selectedColor.withOpacity(0.2) : Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: Text(e, style: const TextStyle(fontSize: 24)),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            TextButton(
                              onPressed: () => setState(() => _showAllEmojis = !_showAllEmojis),
                              child: Text(_showAllEmojis ? 'Show less' : 'Show more'),
                            ),
                            // const SizedBox(width: 8),
                            // ElevatedButton.icon(
                            //   onPressed: _pickImage,
                            //   icon: const Icon(Icons.image),
                            //   label: const Text('Pick Image'),
                            // ),
                            const SizedBox(width: 8),
                            if (_imagePath != null)
                              ClipOval(
                                child: Image.file(File(_imagePath!), width: 48, height: 48, fit: BoxFit.cover),
                              ),
                          ],
                        ),
                        // const SizedBox(height: 12),
                        // Row(
                        //   children: [
                        //     ElevatedButton.icon(
                        //       onPressed: _pickImage,
                        //       icon: const Icon(Icons.image),
                        //       label: const Text('Pick Image'),
                        //     ),
                        //     const SizedBox(width: 12),
                        //     if (_imagePath != null)
                        //       ClipOval(
                        //         child: Image.file(File(_imagePath!), width: 48, height: 48, fit: BoxFit.cover),
                        //       ),
                        //   ],
                        // ),
                        const SizedBox(height: 20),

                        TextFormField(
                          controller: _descriptionController,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            hintText: 'Enter party description',
                            prefixIcon: Icon(Icons.description),
                          ),
                          maxLines: 1,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter description';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        const Text(
                          'Select Party Color',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),

                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: _availableColors.map((color) {
                            final isSelected = color == _selectedColor;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedColor = color;
                                });
                              },
                              child: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? Colors.black
                                        : Colors.transparent,
                                    width: 3,
                                  ),
                                  boxShadow: [
                                    if (isSelected)
                                      BoxShadow(
                                        color: color.withOpacity(0.5),
                                        blurRadius: 8,
                                        spreadRadius: 2,
                                      ),
                                  ],
                                ),
                                child: isSelected
                                    ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 28,
                                )
                                    : null,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                CustomButton(
                  text: _isEditMode ? 'Update Party' : 'Create Party',
                  onPressed: _createParty,
                  color: _selectedColor,
                  icon: _isEditMode ? Icons.save : Icons.add_circle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
