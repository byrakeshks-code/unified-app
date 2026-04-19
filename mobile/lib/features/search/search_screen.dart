import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../categories/category_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery});
  final String? initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _c;
  Timer? _debounce;
  String? _active;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: widget.initialQuery ?? '');
    _active = widget.initialQuery;
  }

  @override
  void dispose() {
    _c.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      setState(() => _active = v.trim().isEmpty ? null : v.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _c,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          onSubmitted: _onChanged,
          decoration: const InputDecoration(
            hintText: 'Search templates, media, stickers',
            border: InputBorder.none,
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
      ),
      body: _active == null
          ? const _SearchHint()
          : CategoryScreen(query: _active, title: 'Results for "$_active"'),
    );
  }
}

class _SearchHint extends StatelessWidget {
  const _SearchHint();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.space24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_rounded, size: 48),
            const SizedBox(height: AppTheme.space12),
            Text('Type to search', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppTheme.space4),
            Text('Templates, media, and sticker packs — all in one place.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
