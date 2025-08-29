// lib/views/home_page.dart
import 'package:flutter/material.dart';
import '../controllers/neo_controller.dart';
import 'feed_tab.dart';
import 'lookup_tab.dart';
import 'browse_tab.dart';

enum TabKind { feed, lookup, browse }

class HomePage extends StatefulWidget {
  final NeoController controller;
  const HomePage({super.key, required this.controller});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  TabKind current = TabKind.feed;

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (current) {
      case TabKind.feed:
        body = FeedTab(controller: widget.controller);
        break;
      case TabKind.lookup:
        body = LookupTab(controller: widget.controller);
        break;
      case TabKind.browse:
        body = BrowseTab(controller: widget.controller);
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Asteroides próximos da Terra — NASA NeoWs'),
        centerTitle: true,
      ),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: TabKind.values.indexOf(current),
        onDestinationSelected: (i) => setState(() => current = TabKind.values[i]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.calendar_today), label: 'Feed'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Lookup'),
          NavigationDestination(icon: Icon(Icons.public), label: 'Browse'),
        ],
      ),
    );
  }
}
