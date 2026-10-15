import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A vertical incoming-call slider with an idle bounce animation.
///
/// The user drags the call button up to accept or down to decline. Releasing
/// the button at the end of the track invokes [onAccept] or [onDecline]; the
/// button then animates back to its resting position. While idle, the button
/// bounces and wiggles with haptic feedback to draw attention.
///
/// Screen-reader users get [acceptText] and [declineText] as custom semantics
/// actions, so the call can be answered or rejected without dragging.
///
/// {@tool snippet}
/// Basic usage:
///
/// ```dart
/// BouncingCallSlider(
///   onAccept: () => print('Call accepted'),
///   onDecline: () => print('Call declined'),
/// )
/// ```
/// {@end-tool}
class BouncingCallSlider extends StatefulWidget {
  /// Creates a bouncing call slider.
  const BouncingCallSlider({
    super.key,
    required this.onAccept,
    required this.onDecline,
    this.acceptText = 'Swipe up to answer',
    this.declineText = 'Swipe down to decline',
    this.textStyle,
    this.acceptTextColor = Colors.grey,
    this.declineTextColor = Colors.grey,
    this.iconColorAccept = Colors.green,
    this.iconColorDecline = Colors.red,
    this.callBtnBackgroundColor = Colors.white,
    this.acceptIcon,
    this.declineIcon,
    this.height = 200,
    this.width = 70,
    this.iconSize = 35,
    this.buttonSize = 70,
  });

  /// Called when the button is released at the top of the track.
  final VoidCallback onAccept;

  /// Called when the button is released at the bottom of the track.
  final VoidCallback onDecline;

  /// Label shown above the button; also the screen-reader accept action.
  final String acceptText;

  /// Label shown below the button; also the screen-reader decline action.
  final String declineText;

  /// Style for both labels. When null, a 16 px medium-weight style using
  /// [acceptTextColor] / [declineTextColor] is used.
  final TextStyle? textStyle;

  /// Color of the accept label when [textStyle] is null.
  final Color acceptTextColor;

  /// Color of the decline label when [textStyle] is null.
  final Color declineTextColor;

  /// Color of the default icon while the button is idle.
  final Color iconColorAccept;

  /// Color reserved for the decline state of the default icon.
  ///
  /// While dragging, the default icon is drawn white on a red/green button.
  final Color iconColorDecline;

  /// Background color of the idle call button. It blends toward green when
  /// dragged up and toward red when dragged down.
  final Color callBtnBackgroundColor;

  /// Widget shown inside the button while dragging up. Defaults to
  /// [Icons.call].
  final Widget? acceptIcon;

  /// Widget shown inside the button while dragging down. Defaults to
  /// [Icons.call_end].
  final Widget? declineIcon;

  /// Total height of the slider track, in logical pixels.
  ///
  /// The button can travel 80 % of this upward and 40 % downward.
  final double height;

  /// Minimum width of the slider's touch area, in logical pixels.
  final double width;

  /// Size of the default accept/decline icons.
  final double iconSize;

  /// Diameter of the circular call button.
  final double buttonSize;

  @override
  State<BouncingCallSlider> createState() => _BouncingCallSliderState();
}

class _BouncingCallSliderState extends State<BouncingCallSlider>
    with TickerProviderStateMixin {
  static const double _acceptLimitFraction = 0.8;
  static const double _declineLimitFraction = 0.4;
  static const double _bounceTop = -20;
  static const double _bounceTriggerOffset = 19.5;
  static const double _labelGap = 40;
  static const double _labelFontSize = 16;

  /// Vertical drag offset of the button; negative is up (accept).
  double _dragPosition = 0;
  bool _hapticTriggered = false;
  bool _hasTriggeredAtTop = false;

  /// Returns the button to rest after a drag.
  late final AnimationController _resetController;
  late Animation<double> _resetAnimation;

  /// Idle up/down bounce.
  late final AnimationController _bounceController;
  late final Animation<double> _bounceAnimation;

  /// Wiggle played each time the bounce reaches the top.
  late final AnimationController _rotationController;
  late final Animation<double> _rotationAnimation;

  bool get _isDragging => _dragPosition != 0;

  double get _acceptDragLimit => widget.height * _acceptLimitFraction;

  double get _declineDragLimit => widget.height * _declineLimitFraction;

  @override
  void initState() {
    super.initState();

    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _resetAnimation = const AlwaysStoppedAnimation<double>(0);
    // A single persistent listener; [_animateReset] only swaps the tween.
    _resetController.addListener(() {
      setState(() => _dragPosition = _resetAnimation.value);
    });

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _bounceAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: _bounceTop,
          end: 10,
        ).chain(CurveTween(curve: Curves.easeInCubic)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 10,
          end: _bounceTop,
        ).chain(CurveTween(curve: Curves.easeOutExpo)),
        weight: 90,
      ),
    ]).animate(_bounceController);

    // Wiggle and buzz once each time the bounce reaches the top.
    _bounceAnimation.addListener(() {
      final value = _bounceAnimation.value;
      if (!_isDragging &&
          value <= -_bounceTriggerOffset &&
          !_hasTriggeredAtTop) {
        _hasTriggeredAtTop = true;
        _rotationController.forward(from: 0);
        HapticFeedback.mediumImpact();
      }
      if (value > -_bounceTriggerOffset && _hasTriggeredAtTop) {
        _hasTriggeredAtTop = false;
      }
    });

    _rotationAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -0.50), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -0.50, end: 0.50), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.50, end: -0.30), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -0.30, end: 0.30), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.30, end: 0), weight: 1),
    ]).animate(_rotationController);
  }

  @override
  void dispose() {
    _resetController.dispose();
    _bounceController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  void _handleDragStart(DragStartDetails details) {
    // Grabbing the button mid-reset continues from where it is.
    _resetController.stop();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final acceptLimit = _acceptDragLimit;
    final declineLimit = _declineDragLimit;
    setState(() {
      final next = _dragPosition + details.delta.dy;
      _dragPosition = next < 0
          ? next.clamp(-acceptLimit, 0)
          : next.clamp(0, declineLimit);
    });

    // Buzz once per drag when nearing either end of the track.
    if (!_hapticTriggered &&
        (_dragPosition < -acceptLimit * 0.8 - 5 ||
            _dragPosition > declineLimit * 0.4 + 5)) {
      HapticFeedback.mediumImpact();
      _hapticTriggered = true;
    }
  }

  /// Fires a callback when the button was released at either end.
  void _handleDragEnd(DragEndDetails details) {
    if (_dragPosition <= -_acceptDragLimit + 1) {
      widget.onAccept();
    } else if (_dragPosition >= _declineDragLimit - 1) {
      widget.onDecline();
    }
    _animateReset();
  }

  void _animateReset() {
    _resetAnimation = Tween<double>(
      begin: _dragPosition,
      end: 0,
    ).animate(_resetController);
    _resetController.forward(from: 0);
    _hapticTriggered = false;
  }

  /// Blends the button toward green (accept) or red (decline).
  Color _resolveButtonColor() {
    if (_dragPosition < 0) {
      final ratio = (-_dragPosition / _acceptDragLimit).clamp(0.0, 1.0);
      return Color.lerp(widget.callBtnBackgroundColor, Colors.green, ratio)!;
    }
    if (_dragPosition > 0) {
      final ratio = (_dragPosition / _declineDragLimit).clamp(0.0, 1.0);
      return Color.lerp(widget.callBtnBackgroundColor, Colors.red, ratio)!;
    }
    return widget.callBtnBackgroundColor;
  }

  Widget _resolveIcon() {
    final iconColor = _isDragging ? Colors.white : widget.iconColorAccept;
    final defaultAcceptIcon = Icon(
      Icons.call,
      color: iconColor,
      size: widget.iconSize,
    );
    if (_dragPosition < 0) return widget.acceptIcon ?? defaultAcceptIcon;
    if (_dragPosition > 0) {
      return widget.declineIcon ??
          Icon(Icons.call_end, color: iconColor, size: widget.iconSize);
    }
    return defaultAcceptIcon;
  }

  TextStyle _labelStyle(Color color) {
    return widget.textStyle ??
        TextStyle(
          color: color,
          fontWeight: FontWeight.w500,
          fontSize: _labelFontSize,
        );
  }

  @override
  Widget build(BuildContext context) {
    final acceptLimit = _acceptDragLimit;
    final declineLimit = _declineDragLimit;

    final acceptOpacity =
        (1.0 -
                (_dragPosition.abs() /
                    (_dragPosition < 0 ? acceptLimit : declineLimit)))
            .clamp(0.0, 1.0);
    final declineOpacity = _dragPosition < 0
        ? 0.0
        : (1.0 - (_dragPosition / (declineLimit * 0.6))).clamp(0.0, 1.0);

    return Semantics(
      container: true,
      label: '${widget.acceptText}. ${widget.declineText}',
      customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
        CustomSemanticsAction(label: widget.acceptText): widget.onAccept,
        CustomSemanticsAction(label: widget.declineText): widget.onDecline,
      },
      child: ExcludeSemantics(
        child: GestureDetector(
          onVerticalDragStart: _handleDragStart,
          onVerticalDragUpdate: _handleDragUpdate,
          onVerticalDragEnd: _handleDragEnd,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: widget.width),
            child: SizedBox(
              height: widget.height,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AnimatedBuilder(
                    animation: _bounceAnimation,
                    builder: (context, child) {
                      final offset = _isDragging
                          ? _dragPosition
                          : _bounceAnimation.value;
                      return Transform.translate(
                        offset: Offset(0, offset),
                        child: child,
                      );
                    },
                    child: Column(
                      children: [
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 50),
                          opacity: acceptOpacity,
                          child: Text(
                            widget.acceptText,
                            style: _labelStyle(widget.acceptTextColor),
                          ),
                        ),
                        const SizedBox(height: _labelGap),
                        _buildButton(),
                      ],
                    ),
                  ),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 50),
                    opacity: declineOpacity,
                    child: Text(
                      widget.declineText,
                      style: _labelStyle(widget.declineTextColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButton() {
    return Container(
      height: widget.buttonSize,
      width: widget.buttonSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _resolveButtonColor(),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 5,
            spreadRadius: 0.1,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(4),
      child: AnimatedBuilder(
        animation: _rotationAnimation,
        builder: (context, child) {
          return Transform.rotate(
            angle: _isDragging ? 0 : _rotationAnimation.value,
            child: child,
          );
        },
        child: _resolveIcon(),
      ),
    );
  }
}
