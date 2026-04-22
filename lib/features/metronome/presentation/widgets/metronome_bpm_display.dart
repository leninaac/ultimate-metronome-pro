import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ultimate_metronome_pro/design_system/painters/circle_stroke_geometric_shape_painter.dart';
import 'package:ultimate_metronome_pro/design_system/typography/app_font_names.dart';
import 'package:ultimate_metronome_pro/features/metronome/presentation/providers/metronome_notifier.dart';

class MetronomeBpmDisplay extends ConsumerStatefulWidget {
  const MetronomeBpmDisplay({
    super.key,
    required this.screenWidth,
    required this.screenHeight,
  });

  final double screenWidth;
  final double screenHeight;

  @override
  ConsumerState<MetronomeBpmDisplay> createState() => _MetronomeBpmDisplayState();
}

class _MetronomeBpmDisplayState extends ConsumerState<MetronomeBpmDisplay> {
  late TextEditingController _bpmTextController;
  late FocusNode _bpmFocusNode;

  @override
  void initState() {
    super.initState();
    final bpm = ref.read(metronomeNotifierProvider).bpm;
    _bpmTextController = TextEditingController(text: bpm.toInt().toString());
    _bpmFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _bpmTextController.dispose();
    _bpmFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metronome = ref.watch(metronomeNotifierProvider);
    final notifier = ref.read(metronomeNotifierProvider.notifier);

    // Sincroniza o campo de texto quando o BPM muda externamente (slider, +/-).
    ref.listen(metronomeNotifierProvider, (prev, next) {
      if (!_bpmFocusNode.hasFocus && prev?.bpm != next.bpm) {
        _bpmTextController.text = next.bpm.toInt().toString();
      }
    });

    final sw = widget.screenWidth;
    final sh = widget.screenHeight;
    final paddingHorizontal = sw * 0.08;
    final paddingVertical = sh * 0.02;

    return Padding(
      padding: EdgeInsets.only(
        top: paddingVertical,
        left: paddingHorizontal,
        right: paddingHorizontal,
      ),
      child: GestureDetector(
        onTap: () => _bpmFocusNode.requestFocus(),
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              painter: CircleStrokeGeometricShapePainter(
                lineColor: Colors.white,
                strokeWidth: sw * 0.005,
              ),
              size: Size(sw * 0.4, sw * 0.4),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  metronome.bpm.toInt().toString(),
                  style: TextStyle(
                    fontFamily: AppFonts.modernSansFont,
                    fontSize: sw * 0.15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'BPM',
                  style: TextStyle(
                    fontFamily: AppFonts.modernSansFont,
                    fontSize: sw * 0.07,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            Opacity(
              opacity: 0,
              child: TextField(
                controller: _bpmTextController,
                focusNode: _bpmFocusNode,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration.collapsed(hintText: null),
                onChanged: (value) {
                  final parsed = double.tryParse(value);
                  if (parsed != null) notifier.setBpm(parsed);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
