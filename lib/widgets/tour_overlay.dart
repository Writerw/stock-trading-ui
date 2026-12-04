import 'package:flutter/material.dart';
import '../theme/kite_text.dart';
import '../state/tour.dart';

const Color _blue = Color(0xFF2163F3);
const Color _ink = Color(0xFF1A1A2E);

class TourOverlay extends StatefulWidget {
  const TourOverlay({super.key});
  @override
  State<TourOverlay> createState() => _TourOverlayState();
}

class _TourOverlayState extends State<TourOverlay> with SingleTickerProviderStateMixin {
  Rect? _rect;
  int _retries = 0;
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();

  @override
  void initState() {
    super.initState();
    TourController.I.addListener(_onTour);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateRect());
  }

  @override
  void dispose() {
    TourController.I.removeListener(_onTour);
    _pulse.dispose();
    super.dispose();
  }

  void _onTour() {
    _retries = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateRect());
    if (mounted) setState(() {});
  }

  void _updateRect() {
    if (!mounted || !TourController.I.active) return;
    final step = TourController.I.step;
    if (step.target == null) {
      setState(() => _rect = null);
      return;
    }
    final ctx = step.target!.currentContext;
    final box = ctx?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) {
      if (_retries < 10) {
        _retries++;
        Future.delayed(const Duration(milliseconds: 90), _updateRect);
      } else {
        setState(() => _rect = null);
      }
      return;
    }
    final off = box.localToGlobal(Offset.zero);
    setState(() => _rect = off & box.size);
  }

  Future<void> _interact() async {
    final step = TourController.I.step;
    if (step.onInteract != null) {
      await step.onInteract!(context);
    }
    if (mounted) TourController.I.next();
  }

  @override
  Widget build(BuildContext context) {
    final step = TourController.I.step;
    final screen = MediaQuery.of(context).size;
    final hole = _rect == null ? null : _rect!.inflate(8);

    return Stack(
      children: [
        // dark scrim with the spotlight hole punched out
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _ScrimPainter(hole, step.circle)),
          ),
        ),
        // absorb taps on the rest of the screen
        Positioned.fill(
          child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () {}),
        ),
        // interactive hole (tap / long-press runs the real action, then advances)
        if (hole != null && step.onInteract != null)
          Positioned(
            left: hole.left,
            top: hole.top,
            width: hole.width,
            height: hole.height,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _interact,
              onLongPress: _interact,
            ),
          ),
        // pulsing ring around the hole
        if (hole != null)
          Positioned.fromRect(
            rect: hole,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (_, __) {
                  final t = _pulse.value;
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(step.circle ? hole.height : 12),
                      border: Border.all(color: _blue.withOpacity(1 - t), width: 2 + 2 * (1 - t)),
                    ),
                  );
                },
              ),
            ),
          ),
        // tooltip card
        _positionedCard(step, screen, hole),
      ],
    );
  }

  Widget _positionedCard(TourStep step, Size screen, Rect? hole) {
    final card = _card(step);
    if (hole == null) {
      return Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: card));
    }
    final below = hole.center.dy < screen.height / 2;
    return Positioned(
      left: 16,
      right: 16,
      top: below ? hole.bottom + 16 : null,
      bottom: below ? null : (screen.height - hole.top) + 16,
      child: card,
    );
  }

  Widget _card(TourStep step) {
    final c = TourController.I;
    final total = c.steps.length;
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 18)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(step.title, style: inter(fontSize: 17, fontWeight: FontWeight.w700, color: _ink)),
            const SizedBox(height: 6),
            Text(step.body, style: inter(fontSize: 13.5, color: const Color(0xFF55566A), height: 1.35)),
            if (step.hint != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                    color: const Color(0xFFE7F0FD), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.touch_app, size: 15, color: _blue),
                    const SizedBox(width: 6),
                    Text(step.hint!, style: inter(fontSize: 12, fontWeight: FontWeight.w600, color: _blue)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (step.isWelcome)
              Row(
                children: [
                  Expanded(child: _btn('Skip', () => c.finish(), outline: true)),
                  const SizedBox(width: 10),
                  Expanded(child: _btn('Start tour', () => c.next())),
                ],
              )
            else if (step.isFinish)
              _btn('Finish', () => c.finish())
            else
              Row(
                children: [
                  Text('${c.index}/${total - 2}',
                      style: inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF9B9BAF))),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => c.finish(),
                    child: Text('Skip tour',
                        style: inter(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF9B9BAF))),
                  ),
                  const SizedBox(width: 16),
                  _btn('Next', () => c.next(), compact: true),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _btn(String label, VoidCallback onTap, {bool outline = false, bool compact = false}) {
    return Material(
      color: outline ? Colors.white : _blue,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: compact ? 22 : 12, vertical: 11),
          decoration: outline
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFD5D8E0)))
              : null,
          child: Text(label,
              style: inter(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: outline ? _ink : Colors.white)),
        ),
      ),
    );
  }
}

class _ScrimPainter extends CustomPainter {
  final Rect? hole;
  final bool circle;
  _ScrimPainter(this.hole, this.circle);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withOpacity(0.62);
    if (hole == null) {
      canvas.drawRect(Offset.zero & size, paint);
      return;
    }
    final outer = Path()..addRect(Offset.zero & size);
    final Path inner;
    if (circle) {
      inner = Path()..addOval(hole!);
    } else {
      inner = Path()..addRRect(RRect.fromRectAndRadius(hole!, const Radius.circular(12)));
    }
    final diff = Path.combine(PathOperation.difference, outer, inner);
    canvas.drawPath(diff, paint);
  }

  @override
  bool shouldRepaint(covariant _ScrimPainter old) => old.hole != hole || old.circle != circle;
}
