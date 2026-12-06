//  Tab lists every news where the admin can search, edit and delete.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gamevault/models/news_model.dart';
import 'package:gamevault/providers/news_provider.dart';
import 'package:gamevault/screens/admin/news_form_screen.dart';
import 'package:gamevault/utils/dialogs.dart';
import 'package:gamevault/widgets/admin_list_tile.dart';
import 'package:gamevault/widgets/app_search_field.dart';
import 'package:gamevault/widgets/logout_button.dart';
import 'package:gamevault/widgets/state_views.dart';

class ManageNewsTab extends StatefulWidget {
  const ManageNewsTab({super.key});

  @override
  State<ManageNewsTab> createState() => _ManageNewsTabState();
}

class _ManageNewsTabState extends State<ManageNewsTab> {
  String _query = '';

  Future<void> _openForm([NewsArticle? article]) async {
    final message = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => NewsFormScreen(article: article)),
    );
    if (message != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _delete(NewsArticle article) async {
    final provider = context.read<NewsProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await confirmDelete(context, article.title);
    if (!confirmed) return;

    final error = await provider.deleteNews(article.id);
    messenger.showSnackBar(SnackBar(content: Text(error ?? 'Article deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final news = context.watch<NewsProvider>();
    final q = _query.trim().toLowerCase();
    final results = news.articles
        .where((a) => q.isEmpty || a.title.toLowerCase().contains(q))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Manage News'), actions: const [LogoutButton()]),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add news'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: AppSearchField(
              hint: 'Search news',
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(child: _buildBody(news, results)),
        ],
      ),
    );
  }

  Widget _buildBody(NewsProvider news, List<NewsArticle> results) {
    if (news.isLoading && news.articles.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (news.errorMessage != null && news.articles.isEmpty) {
      return ErrorRetryView(message: news.errorMessage!, onRetry: news.loadNews);
    }
    if (news.articles.isEmpty) {
      return const EmptyView(message: 'No news yet.\nTap "Add news" to publish the first article.');
    }
    if (results.isEmpty) {
      return const EmptyView(message: 'No articles match your search.');
    }

    return RefreshIndicator(
      onRefresh: news.loadNews,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        itemCount: results.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final article = results[index];
          return AdminListTile(
            imageUrl: article.imageUrl,
            title: article.title,
            subtitle: article.dateLabel,
            onEdit: () => _openForm(article),
            onDelete: () => _delete(article),
          );
        },
      ),
    );
  }
}