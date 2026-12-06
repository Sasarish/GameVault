// The game adding/ updating form
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/models/game_model.dart';
import 'package:gamevault/providers/games_provider.dart';
import 'package:gamevault/config/app_theme.dart';
import 'package:gamevault/utils/format_utils.dart';
import 'package:gamevault/widgets/app_dropdown_field.dart';
import 'package:gamevault/widgets/app_text_field.dart';
import 'package:gamevault/widgets/primary_button.dart';

class GameFormScreen extends StatefulWidget {
  final Game? game;

  const GameFormScreen({super.key, this.game});

  @override
  State<GameFormScreen> createState() => _GameFormScreenState();
}

class _GameFormScreenState extends State<GameFormScreen> {
  // Dropdown menu choices
  static const _genres = [
    'Action', 'Adventure', 'RPG', 'Shooter', 'Sports', 'Racing',
    'Horror', 'Strategy', 'Simulation', 'Fighting', 'Puzzle', 'Other',
  ];
  static const _platforms = ['PS5', 'PS4', 'PS5 / PS4', 'PS VR2'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _ratingController;
  late final TextEditingController _coverController;
  late final TextEditingController _purchaseController;

  late String _genre;
  late String _platform;
  late final List<String> _genreOptions;
  late final List<String> _platformOptions;
  DateTime? _releaseDate;
  bool _isUpcoming = false;
  bool _isSaving = false;

  bool get _isEditing => widget.game != null;

  @override
  void initState() {
    super.initState();
    final game = widget.game;

    // Update game form  fields with the existing values
    _titleController = TextEditingController(text: game?.title ?? '');
    _descriptionController = TextEditingController(text: game?.description ?? '');
    _priceController = TextEditingController(text: game == null ? '' : game.price.toString());
    _ratingController = TextEditingController(text: game == null ? '' : game.rating.toString());
    _coverController = TextEditingController(text: game?.coverImage ?? '');
    _purchaseController = TextEditingController(text: game?.purchaseUrl ?? '');

    _genre = game?.genre ?? _genres.first;
    _platform = game?.platform ?? _platforms.first;
    _releaseDate = game?.releaseDate;
    _isUpcoming = game?.isUpcoming ?? false;


    _genreOptions = [..._genres, if (!_genres.contains(_genre)) _genre];
    _platformOptions = [..._platforms, if (!_platforms.contains(_platform)) _platform];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _ratingController.dispose();
    _coverController.dispose();
    _purchaseController.dispose();
    super.dispose();
  }

  // checking whether is http web link or not
  bool _isWebUrl(String value) =>
      RegExp(r'^https?://\S+$', caseSensitive: false).hasMatch(value.trim());

  Future<void> _pickDate() async {
    final current = _releaseDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current != null
          ? DateTime(current.year, current.month, current.day)
          : DateTime.now(),
      firstDate: DateTime(1990),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      // Saving date as a UTC date
      setState(() => _releaseDate = DateTime.utc(picked.year, picked.month, picked.day));
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isUpcoming && _releaseDate == null) {
      _showMessage('Please choose a release date for an upcoming game.');
      return;
    }

    setState(() => _isSaving = true);

    // Sending data to the API
    final data = <String, dynamic>{
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'genre': _genre,
      'platform': _platform,
      'price': double.tryParse(_priceController.text.trim()) ?? 0,
      'rating': double.tryParse(_ratingController.text.trim()) ?? 0,
      'coverImage': _coverController.text.trim(),
      'purchaseUrl': _purchaseController.text.trim(),
      'isUpcoming': _isUpcoming,
      if (_releaseDate != null) 'releaseDate': _releaseDate!.toIso8601String(),
    };

    final games = context.read<GamesProvider>();
    final error = _isEditing
        ? await games.updateGame(widget.game!.id, data)
        : await games.addGame(data);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (error == null) {
      // Close the form with message
      Navigator.pop(context, _isEditing ? 'Game updated' : 'Game added');
    } else {
      _showMessage(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit game' : 'Add game')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                AppTextField(
                  controller: _titleController,
                  label: 'Title',
                  icon: Icons.title,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter the title' : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  icon: Icons.notes,
                  maxLines: 5,
                  validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a description' : null,
                ),
                const SizedBox(height: 16),
                AppDropdownField(
                  label: 'Genre',
                  icon: Icons.category_outlined,
                  value: _genre,
                  options: _genreOptions,
                  onChanged: (value) => setState(() => _genre = value),
                ),
                const SizedBox(height: 16),
                AppDropdownField(
                  label: 'Platform',
                  icon: Icons.videogame_asset_outlined,
                  value: _platform,
                  options: _platformOptions,
                  onChanged: (value) => setState(() => _platform = value),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _priceController,
                  label: 'Price (USD, 0 for free)',
                  icon: Icons.attach_money,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null; // empty means 0
                    final price = double.tryParse(v.trim());
                    return (price == null || price < 0) ? 'Enter a valid price' : null;
                  },
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _ratingController,
                  label: 'Rating (0 - 10)',
                  icon: Icons.star_outline,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final rating = double.tryParse(v.trim());
                    return (rating == null || rating < 0 || rating > 10)
                        ? 'Rating must be between 0 and 10'
                        : null;
                  },
                ),
                const SizedBox(height: 16),
                // Release date: tap to open the date picker
                InkWell(
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: AppTheme.inputDecoration('Release date', Icons.event),
                    child: Text(formatDate(_releaseDate, fallback: 'Tap to choose a date')),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _coverController,
                  label: 'Cover image link',
                  icon: Icons.image_outlined,
                  keyboardType: TextInputType.url,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Enter the cover image link';
                    return _isWebUrl(v) ? null : 'Enter a valid link (https://...)';
                  },
                ),
                const SizedBox(height: 16),
                // The admin pastes the official PlayStation page here; customers' Buy button opens it
                AppTextField(
                  controller: _purchaseController,
                  label: 'PlayStation purchase link (optional)',
                  icon: Icons.shopping_cart_outlined,
                  keyboardType: TextInputType.url,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    return _isWebUrl(v) ? null : 'Enter a valid link (https://...)';
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Upcoming game'),
                  subtitle: const Text('Shown in the Upcoming section instead of All Games'),
                  value: _isUpcoming,
                  onChanged: (value) => setState(() => _isUpcoming = value),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  text: _isEditing ? 'Save changes' : 'Add game',
                  isLoading: _isSaving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}