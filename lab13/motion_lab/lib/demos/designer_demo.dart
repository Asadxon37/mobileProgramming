import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

const _riveAsset = 'assets/rive/motion.riv';
const _riveNetwork = 'https://cdn.rive.app/animations/vehicles.riv';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo> with TickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this);
  late final AnimationController _like = AnimationController(vsync: this);
  bool _liked = false;

  SMIInput? _input;
  bool _riveOn = false;
  bool? _hasRiveAsset; // null while checking

  @override
  void initState() {
    super.initState();
    rootBundle.load(_riveAsset).then((_) {
      if (mounted) setState(() => _hasRiveAsset = true);
    }).catchError((Object _) {
      if (mounted) setState(() => _hasRiveAsset = false);
    });
  }

  @override
  void dispose() {
    _lottie.dispose();
    _like.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() => _liked = !_liked);
    _liked ? _like.forward() : _like.reverse();
  }

  void _onRiveInit(Artboard artboard) {
    if (artboard.stateMachines.isEmpty) {
      debugPrint('This Rive file has no state machine');
      return;
    }
    final machine = artboard.stateMachines.first;
    final controller = StateMachineController.fromArtboard(artboard, machine.name);
    if (controller == null) return;
    artboard.addController(controller);
    debugPrint('Using state machine: ${machine.name}');
    for (final i in controller.inputs) {
      debugPrint('Rive input: ${i.name} (${i.runtimeType})');
    }
    if (controller.inputs.isNotEmpty) _input = controller.inputs.first;
  }

  void _pressRiveInput() {
    final i = _input;
    if (i is SMITrigger) {
      i.fire();
    } else if (i is SMIBool) {
      _riveOn = !_riveOn;
      i.value = _riveOn;
    } else if (i is SMINumber) {
      i.value = i.value + 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: exported from After Effects as JSON'),
          Lottie.asset(
            'assets/lottie/success.json',
            controller: _lottie,
            height: 160,
            onLoaded: (composition) {
              _lottie
                ..duration = composition.duration
                ..forward();
            },
          ),
          FilledButton(
            onPressed: () => _lottie.forward(from: 0),
            child: const Text('Play again'),
          ),
          const SizedBox(height: 24),
          const Text('Lottie like button: tap to play, tap again to reverse'),
          GestureDetector(
            key: const Key('like-button'),
            onTap: _toggleLike,
            child: Lottie.asset(
              'assets/lottie/like.json',
              controller: _like,
              height: 100,
              onLoaded: (composition) => _like.duration = composition.duration,
            ),
          ),
          const SizedBox(height: 24),
          const Text('Rive: a .riv file with its own state machine'),
          SizedBox(
            height: 240,
            child: switch (_hasRiveAsset) {
              null => const Center(child: CircularProgressIndicator()),
              true => RiveAnimation.asset(
                  _riveAsset,
                  onInit: _onRiveInit,
                  fit: BoxFit.contain,
                ),
              false => RiveAnimation.network(
                  _riveNetwork,
                  onInit: _onRiveInit,
                  fit: BoxFit.contain,
                ),
            },
          ),
          if (_hasRiveAsset == false)
            const Text(
              'Showing the Rive network sample (vehicles.riv). See NOTES.md.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          if (_hasRiveAsset != null)
            FilledButton(
              onPressed: _pressRiveInput,
              child: const Text('Toggle Rive input'),
            ),
        ],
      ),
    );
  }
}