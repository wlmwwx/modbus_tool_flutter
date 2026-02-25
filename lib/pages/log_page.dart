import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../models/log_entry.dart';
import '../providers/log_provider.dart';
import '../services/data_export.dart';

class LogPage extends ConsumerStatefulWidget {
  const LogPage({super.key});

  @override
  ConsumerState<LogPage> createState() => _LogPageState();
}

class _LogPageState extends ConsumerState<LogPage> {
  final ScrollController _scrollController = ScrollController();
  bool _autoScroll = true;
  bool _showSearch = false;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.hasClients) {
        final atBottom = _scrollController.offset >=
            _scrollController.position.maxScrollExtent - 50;
        if (_autoScroll != atBottom) setState(() => _autoScroll = atBottom);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = ref.watch(filteredLogProvider);
    final logNotifier = ref.read(logProvider.notifier);
    final filter = ref.watch(logFilterProvider);

    // Auto-scroll to bottom when new entries arrive
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_autoScroll && _scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.logTitle),
        actions: [
          // Export
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: l10n.exportCsv,
            onPressed: () async {
              final entries = ref.read(filteredLogProvider);
              if (entries.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.noLogEntriesToExport)),
                );
                return;
              }
              try {
                await DataExport.exportLog(entries);
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.exportFailed(e.toString()))),
                  );
                }
              }
            },
          ),
          // Search toggle
          IconButton(
            icon: Icon(_showSearch ? Icons.search_off : Icons.search),
            tooltip: _showSearch ? l10n.hideSearch : l10n.search,
            onPressed: () => setState(() {
              _showSearch = !_showSearch;
              if (!_showSearch) {
                _searchController.clear();
              }
            }),
          ),
          // Clear
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: l10n.clearLog,
            onPressed: () => ref.read(logProvider.notifier).clear(),
          ),
          // Pause/Resume
          IconButton(
            icon: Icon(logNotifier.isPaused ? Icons.play_arrow : Icons.pause),
            tooltip: logNotifier.isPaused ? l10n.resumeLogging : l10n.pauseLogging,
            onPressed: () {
              setState(() {
                if (logNotifier.isPaused) {
                  logNotifier.resume();
                } else {
                  logNotifier.pause();
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          _buildFilterChips(filter),

          // Search bar (if visible)
          if (_showSearch) _buildSearchBar(),

          const Divider(height: 1),

          // Log entries list
          Expanded(
            child: entries.isEmpty
                ? Center(child: Text(l10n.noEntries))
                : _buildLogList(entries),
          ),

          // Entry count
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              l10n.entries(entries.length),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(LogDirection? activeFilter) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          FilterChip(
            label: Text(l10n.all),
            selected: activeFilter == null,
            onSelected: (_) =>
                ref.read(logFilterProvider.notifier).state = null,
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(l10n.txOnly),
            selected: activeFilter == LogDirection.tx,
            onSelected: (_) =>
                ref.read(logFilterProvider.notifier).state = LogDirection.tx,
            avatar: const Icon(Icons.arrow_upward, size: 16),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(l10n.rxOnly),
            selected: activeFilter == LogDirection.rx,
            onSelected: (_) =>
                ref.read(logFilterProvider.notifier).state = LogDirection.rx,
            avatar: const Icon(Icons.arrow_downward, size: 16),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(l10n.errorsOnly),
            selected: activeFilter == LogDirection.error,
            onSelected: (_) =>
                ref.read(logFilterProvider.notifier).state = LogDirection.error,
            avatar: const Icon(Icons.error_outline, size: 16, color: Colors.red),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: l10n.searchHint,
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 20),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _buildLogList(List<LogEntry> entries) {
    final l10n = context.l10n;
    // Apply search filter
    final searchText = _searchController.text.toLowerCase();
    final filtered = searchText.isEmpty
        ? entries
        : entries.where((e) {
            final hex = e.data
                .map((b) => b.toRadixString(16).padLeft(2, '0'))
                .join(' ');
            return hex.contains(searchText) ||
                (e.errorMessage?.toLowerCase().contains(searchText) ?? false);
          }).toList();

    if (filtered.isEmpty) {
      return Center(child: Text(l10n.noMatchingEntries));
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: filtered.length,
      itemBuilder: (context, index) =>
          _buildLogEntry(context, filtered[index]),
    );
  }

  Widget _buildLogEntry(BuildContext context, LogEntry entry) {
    final theme = Theme.of(context);
    final time = _formatTime(entry.timestamp);
    final hexData = entry.data
        .map((b) => b.toRadixString(16).toUpperCase().padLeft(2, '0'))
        .join(' ');

    final (icon, color, prefix) = switch (entry.direction) {
      LogDirection.tx => (Icons.arrow_upward, Colors.blue, 'Tx'),
      LogDirection.rx => (Icons.arrow_downward, Colors.green, 'Rx'),
      LogDirection.error => (Icons.error_outline, Colors.red, 'Err'),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timestamp
          SizedBox(
            width: 85,
            child: Text(
              time,
              style: theme.textTheme.labelSmall?.copyWith(
                fontFamily: 'monospace',
                color: theme.colorScheme.outline,
              ),
            ),
          ),
          // Direction icon
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          SizedBox(
            width: 24,
            child: Text(
              prefix,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 4),
          // Data
          Expanded(
            child: entry.direction == LogDirection.error &&
                    entry.errorMessage != null
                ? Text(
                    entry.errorMessage!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.red,
                      fontFamily: 'monospace',
                    ),
                  )
                : Text(
                    hexData,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}:'
        '${dt.second.toString().padLeft(2, '0')}.'
        '${dt.millisecond.toString().padLeft(3, '0')}';
  }
}
