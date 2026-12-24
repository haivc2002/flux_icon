import 'package:flutter/material.dart';

import 'flux_icons.g.dart';

void main() {
  FluxIconsAdditional.initialized(appIcons);
  runApp(const FluxExample());
}

class FluxExample extends StatelessWidget {
  const FluxExample({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF006E62)),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(24),
                children: [
                  const Text(
                    'Flux Icon',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Tap any pair to switch icons. Tap again to reverse.',
                  ),
                  const SizedBox(height: 24),
                  const IconPair(
                    'Heart',
                    FIcons.heart,
                    'Favorite',
                    FIcons.heart_fill,
                  ),
                  const IconPair(
                    'Headphones',
                    FIcons.headphone,
                    'Music',
                    FIcons.music,
                  ),
                  const IconPair(
                    'Message',
                    FIcons.message_fill,
                    'Chart',
                    FIcons.chart_fill,
                  ),
                  const IconPair(
                    'Bell',
                    FIcons.notification,
                    'Mute',
                    FIcons.volume_off,
                  ),
                  IconPair(
                    'Custom order',
                    FIcons.ext.order,
                    'Complete',
                    FIcons.check_circle_fill,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class IconPair extends StatefulWidget {
  const IconPair(
    this.firstName,
    this.first,
    this.secondName,
    this.second, {
    super.key,
  });

  final String firstName;
  final FIconsData first;
  final String secondName;
  final FIconsData second;

  @override
  State<IconPair> createState() => _IconPairState();
}

class _IconPairState extends State<IconPair> {
  bool _switched = false;

  @override
  Widget build(BuildContext context) {
    final current = _switched ? widget.secondName : widget.firstName;
    final next = _switched ? widget.firstName : widget.secondName;
    return Card.filled(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 10,
        ),
        leading: FluxIcon(
          _switched ? widget.second : widget.first,
          size: 40,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(current),
        subtitle: Text('Switch to $next'),
        onTap: () => setState(() => _switched = !_switched),
      ),
    );
  }
}
