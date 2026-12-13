import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  void _showDialog() {
    showModal<void>(
      context: context,
      configuration: const FadeScaleTransitionConfiguration(),
      builder: (context) => AlertDialog(
        title: const Text('FadeScaleTransition'),
        content: const Text('This dialog fades and scales in with Material motion.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pre-canned (Material motion)'),
        actions: [
          IconButton(
            tooltip: 'Onboarding (SharedAxisTransition)',
            icon: const Icon(Icons.linear_scale),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const OnboardingDemo()),
            ),
          ),
          IconButton(
            tooltip: 'Dialog (FadeScale)',
            icon: const Icon(Icons.open_in_new),
            onPressed: _showDialog,
          ),
        ],
      ),
      body: PageTransitionSwitcher(
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: _tab == 0
            ? const Inbox(key: ValueKey('inbox'))
            : const Starred(key: ValueKey('starred')),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        children: [
          for (var i = 1; i <= 5; i++)
            OpenContainer<void>(
              closedElevation: 0,
              closedBuilder: (context, open) =>
                  ListTile(title: Text('Message $i'), onTap: open),
              openBuilder: (context, close) => Scaffold(
                appBar: AppBar(title: Text('Message $i')),
                body: const Center(child: Text('The tile grew into this page.')),
              ),
            ),
        ],
      );
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('No starred messages'));
}

/// T13: three-step onboarding, SharedAxisTransition (horizontal).
class OnboardingDemo extends StatefulWidget {
  const OnboardingDemo({super.key});

  @override
  State<OnboardingDemo> createState() => _OnboardingDemoState();
}

class _OnboardingDemoState extends State<OnboardingDemo> {
  static const _steps = [
    (Icons.waving_hand, 'Welcome', 'Meet Motion Lab.'),
    (Icons.animation, 'Move', 'Every screen shows one kind of animation.'),
    (Icons.rocket_launch, 'Go', 'Open a demo and tap around.'),
  ];

  int _step = 0;
  bool _reverse = false;

  void _go(int delta) => setState(() {
        _reverse = delta < 0;
        _step += delta;
      });

  @override
  Widget build(BuildContext context) {
    final (icon, title, text) = _steps[_step];
    return Scaffold(
      appBar: AppBar(title: Text('Onboarding ${_step + 1}/${_steps.length}')),
      body: PageTransitionSwitcher(
        reverse: _reverse,
        transitionBuilder: (child, primary, secondary) => SharedAxisTransition(
          animation: primary,
          secondaryAnimation: secondary,
          transitionType: SharedAxisTransitionType.horizontal,
          child: child,
        ),
        child: Center(
          key: ValueKey(_step),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 96),
              const SizedBox(height: 16),
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              Text(text),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _step > 0 ? () => _go(-1) : null,
                child: const Text('Back'),
              ),
              FilledButton(
                onPressed: _step < _steps.length - 1 ? () => _go(1) : null,
                child: const Text('Next'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
