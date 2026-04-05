// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/search_notifier.dart';
import '../../utils/constant.dart';
import 'search_page.dart';

class SearchBox extends StatefulWidget {
  final bool showVoiceButton;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;

  const SearchBox({
    super.key,
    this.showVoiceButton = true,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  final TextEditingController _searchController = TextEditingController();
  late SearchNotifier _searchNotifier;

  @override
  void initState() {
    super.initState();
    _searchNotifier = context.read<SearchNotifier>();
    _searchNotifier.initSpeech();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch(String query) {
    if (query.trim().isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchPage(search: query),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SearchNotifier>(
      builder: (context, searchNotifier, child) {
        // Update controller text when voice search updates it
        if (searchNotifier.isListening &&
            _searchController.text != searchNotifier.searchQuery) {
          _searchController.text = searchNotifier.searchQuery;
          _searchController.selection = TextSelection.fromPosition(
            TextPosition(offset: searchNotifier.searchQuery.length),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              widget.onChanged?.call(value);
              searchNotifier.onSearchChanged(value);
            },
            onSubmitted: (value) {
              widget.onSubmitted?.call(value);
              _performSearch(value);
            },
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              filled: true,
              fillColor: bodyBg,
              hintText: searchNotifier.isListening
                  ? 'Listening...'
                  : 'Search products...',
              hintStyle: TextStyle(
                color: searchNotifier.isListening
                    ? Colors.blue.shade700
                    : Colors.blue.shade400,
                fontStyle: searchNotifier.isListening
                    ? FontStyle.italic
                    : FontStyle.normal,
              ),
              prefixIcon: Icon(Icons.search, color: Colors.blue.shade400),
              suffixIcon: widget.showVoiceButton
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_searchController.text.isNotEmpty)
                          IconButton(
                            icon:
                                Icon(Icons.clear, color: Colors.blue.shade400),
                            onPressed: () {
                              _searchController.clear();
                              searchNotifier.clearSearch();
                            },
                          ),
                        IconButton(
                          icon: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: searchNotifier.isListening
                                  ? Colors.red.withOpacity(0.1)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(8),
                            child: Icon(
                              searchNotifier.isListening
                                  ? Icons.mic
                                  : Icons.mic_none,
                              color: searchNotifier.isListening
                                  ? Colors.red
                                  : Colors.blue.shade400,
                            ),
                          ),
                          onPressed: () async {
                            if (searchNotifier.isListening) {
                              await searchNotifier.stopVoiceSearch();
                            } else {
                              await searchNotifier.startVoiceSearch();
                            }
                          },
                        ),
                      ],
                    )
                  : (_searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: Colors.blue.shade400),
                          onPressed: () {
                            _searchController.clear();
                            searchNotifier.clearSearch();
                          },
                        )
                      : null),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.blueAccent.shade700),
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.blueAccent.shade700),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        );
      },
    );
  }
}
