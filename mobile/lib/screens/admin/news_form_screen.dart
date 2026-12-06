//  adding and editing the news
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/models/news_model.dart';
import 'package:gamevault/providers/news_provider.dart';
import 'package:gamevault/widgets/app_text_field.dart';
import 'package:gamevault/widgets/primary_button.dart';

class NewsFormScreen extends StatefulWidget {
  // null means = add mode
  final NewsArticle? article;

  const NewsFormScreen({super.key, this.article});

  @override
  State<NewsFormScreen> createState() => _NewsFormScreenState();
}

class _NewsFormScreenState extends State<NewsFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _imageController;
  bool _isSaving = false;

  bool get _isEditing => widget.article != null;

  @override
  void initState() {
    super.initState();
    final article = widget.article;
    _titleController = TextEditingController(text: article?.title ?? '');
    _contentController = TextEditingController(text: article?.content ?? '');
    _imageController = TextEditingController(text: article?.imageUrl ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final data = <String, dynamic>{
      'title': _titleController.text.trim(),
      'content': _contentController.text.trim(),
      'imageUrl': _imageController.text.trim(),
    };

    final news = context.read<NewsProvider>();
    final error = _isEditing
        ? await news.updateNews(widget.article!.id, data)
        : await news.addNews(data);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (error == null) {
      Navigator.pop(context, _isEditing ? 'Article updated' : 'Article added');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit news' : 'Add news')),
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
                  controller: _contentController,
                  label: 'Content',
                  icon: Icons.article_outlined,
                  maxLines: 8,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter the content' : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _imageController,
                  label: 'Image link (optional)',
                  icon: Icons.image_outlined,
                  keyboardType: TextInputType.url,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final isUrl = RegExp(r'^https?://\S+$', caseSensitive: false).hasMatch(v.trim());
                    return isUrl ? null : 'Enter a valid link (https://...)';
                  },
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  text: _isEditing ? 'Save changes' : 'Add news',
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