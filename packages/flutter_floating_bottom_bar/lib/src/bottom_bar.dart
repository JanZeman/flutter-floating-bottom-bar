import 'package:flutter_floating_bottom_bar/src/bottom_bar_scroll_controller_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// [width] & [height] can be used to animate the size of the back to top icon.
/// You can also not use them to keep your icon a constant size.
typedef BackToTopIconBuilder = Widget Function(double width, double height);

/// A floating bottom navigation bar that hides on scroll
/// up and down on the page, with powerful options
/// for controlling the look and feel.
class BottomBar extends StatefulWidget {
  /// The widget displayed below the `BottomBar`.
  ///
  /// This is useful, if the `BottomBar` should react
  /// to scroll events (i.e. hide from view when a [Scrollable]
  /// is being scrolled down and show it again when scrolled up).
  ///
  /// For that, use this exposed `ScrollController` and
  /// you can also add listeners on this `ScrollController`.
  final Widget Function(BuildContext context, ScrollController controller) body;

  ///
  /// This is the child inside the `BottomBar`.
  /// Add a TabBar or any other thing that you want to be floating here.
  final Widget child;

  ///
  /// This is the scroll to top button. It will be hidden when the
  /// `BottomBar` is scrolled up. It will be shown when the `BottomBar`
  /// is scrolled down. Clicking it will scroll the bar on top.
  ///
  /// You can hide this by using the `showIcon` property.
  ///
  /// `width` & `height` can be used to animate the size of the back to top icon.
  /// You can also not use them to keep your icon a constant size.
  final BackToTopIconBuilder? icon;

  ///
  /// The width of the scroll to top button.
  final double iconWidth;

  ///
  /// The height of the scroll to top button.
  final double iconHeight;

  /// The offset to be applied for the icon.
  final Offset iconOffset;

  ///
  /// The color of the `BottomBar`.
  final Color barColor;

  ///
  /// The BoxDecoration for the `BottomBar`.
  final BoxDecoration? barDecoration;

  ///
  /// The BoxDecoration for the scroll to top icon shown when `BottomBar` is hidden.
  final BoxDecoration? iconDecoration;

  ///
  /// The end position in `y-axis` of the SlideTransition of the `BottomBar`.
  final double end;

  ///
  /// The start position in `y-axis` of the SlideTransition of the `BottomBar`.
  final double start;

  ///
  /// The padding/offset from all sides of the bar in double.
  final double offset;

  ///
  /// The duration of the `SlideTransition` of the `BottomBar`.
  final Duration duration;

  ///
  /// The curve of the `SlideTransition` of the `BottomBar`.
  final Curve curve;

  ///
  /// The width of the `BottomBar`.
  final double width;

  ///
  /// The border radius of the `BottomBar`.
  final BorderRadius borderRadius;

  ///
  /// If you don't want the scroll to top button to be visible,
  /// set this to `false`.
  final bool showIcon;

  ///
  /// The alignment of the Stack in which the `BottomBar` is placed.
  final Alignment alignment;

  ///
  /// The alignment of the Bar and the icon in the Stack in which the `BottomBar` is placed.
  final Alignment barAlignment;

  ///
  /// The callback when the `BottomBar` is shown i.e. on response to scroll events.
  final Function()? onBottomBarShown;

  ///
  /// The callback when the `BottomBar` is hidden i.e. on response to scroll events.
  final Function()? onBottomBarHidden;

  ///
  /// To reverse the direction in which the scroll reacts, i.e. if you want to make
  /// the bar visible when you scroll down and hide it when you scroll up, set this
  /// to `true`.
  final bool reverse;

  ///
  /// To reverse the direction in which the scroll to top button scrolls, i.e. if
  /// you want to scroll to bottom, set this to `true`.
  final bool scrollOpposite;

  ///
  /// If you don't want the bar to be hidden ever, set this to `false`.
  final bool hideOnScroll;

  /// If you don't want the bar to be visible while keyboard opened, set this to `false`.
  final bool hideOnVirtualKeyboard;

  ///
  /// The fit property of the `Stack` in which the `BottomBar` is placed.
  final StackFit fit;

  ///
  /// The clipBehaviour property of the `Stack` in which the `BottomBar` is placed.
  final Clip clip;

  ///
  /// If `true`, the bar is only shown at the scroll edge (i.e. top for the 'normal' widgets,
  /// and bottom for the 'reversed' ones). This mode enhances focus on the icon during scrolling.
  final bool showBarAtScrollEdgeOnly;

  const BottomBar({
    required this.body,
    required this.child,
    this.icon,
    this.iconWidth = 30,
    this.iconHeight = 30,
    this.iconOffset = const Offset(0, 0),
    this.barColor = Colors.black,
    this.barDecoration,
    this.iconDecoration,
    this.end = 0,
    this.start = 2,
    this.offset = 10,
    this.duration = const Duration(milliseconds: 120),
    this.curve = Curves.linear,
    this.width = 300,
    this.borderRadius = BorderRadius.zero,
    this.showIcon = true,
    @Deprecated('Use barAlignment instead, this will be removed in a future release')
    this.alignment = Alignment.bottomCenter,
    this.barAlignment = Alignment.bottomCenter,
    this.onBottomBarShown,
    this.onBottomBarHidden,
    this.reverse = false,
    this.scrollOpposite = false,
    this.hideOnScroll = true,
    this.hideOnVirtualKeyboard = false,
    this.showBarAtScrollEdgeOnly = false,
    this.fit = StackFit.loose,
    this.clip = Clip.hardEdge,
    super.key,
  });

  // ignore: library_private_types_in_public_api
  @override
  _BottomBarState createState() => _BottomBarState();
}

class _BottomBarState extends State<BottomBar>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final ScrollController _scrollBottomBarController = ScrollController();
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  late bool _isScrollingDown;
  late bool _isOnTop;
  late bool _isVirtualKeyboardVisible;

  @override
  void initState() {
    _isScrollingDown = widget.reverse;
    _isOnTop = !widget.reverse;
    _isVirtualKeyboardVisible = false;
    WidgetsBinding.instance.addObserver(this);
    myScroll();
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _offsetAnimation = Tween<Offset>(
      begin: Offset(0, widget.start),
      end: Offset(0, widget.end),
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve))
      ..addListener(() {
        if (mounted) {
          setState(() {});
        }
      });
    _controller.forward();
  }

  void showBottomBar() {
    if (widget.hideOnVirtualKeyboard && _isVirtualKeyboardVisible) {
      return;
    }

    if (mounted) {
      setState(() {
        _controller.forward();
      });
    }

    widget.onBottomBarShown?.call();
  }

  void hideBottomBar() {
    if (mounted && widget.hideOnScroll) {
      setState(() {
        _controller.reverse();
      });
    }

    widget.onBottomBarHidden?.call();
  }

  Future<void> myScroll() async {
    _scrollBottomBarController.addListener(() {
      var isAtScrollEdge = _isAtScrollEdge();
      var isContentMovingUp =
          _scrollBottomBarController.position.userScrollDirection == ScrollDirection.reverse;
      var isContentMovingDown =
          _scrollBottomBarController.position.userScrollDirection == ScrollDirection.forward;

      if (!widget.reverse) {
        _handleScrollingForNormalWidget(isAtScrollEdge, isContentMovingUp, isContentMovingDown);
      } else {
        _handleScrollingForReversedWidget(isAtScrollEdge, isContentMovingUp, isContentMovingDown);
      }
    });
  }

  // Helper method to determine if the scroll position is at the edge based on `reverse` property.
  bool _isAtScrollEdge() {
    if (!_scrollBottomBarController.hasClients) {
      return false;
    }

    final position = _scrollBottomBarController.position;
    if (!position.hasContentDimensions) {
      return false;
    }

    if (!widget.reverse) {
      return position.pixels <= position.minScrollExtent;
    } else {
      return position.pixels >= position.maxScrollExtent;
    }
  }

  void _handleScrollingForNormalWidget(
    bool isAtScrollEdge,
    bool isContentMovingUp,
    bool isContentMovingDown,
  ) {
    // When content is moving up, hide the bar
    if (isContentMovingUp && !_isScrollingDown) {
      _isScrollingDown = true;
      _isOnTop = false;
      hideBottomBar();
    }

    // When content is moving down, show the bar unless prevented by the showBarOnTopOnly property
    var shouldShowBar = !widget.showBarAtScrollEdgeOnly || isAtScrollEdge;
    if (isContentMovingDown && _isScrollingDown && shouldShowBar) {
      _isScrollingDown = false;
      _isOnTop = true;
      showBottomBar();
    }
  }

  void _handleScrollingForReversedWidget(
    bool isAtScrollEdge,
    bool isContentMovingUp,
    bool isContentMovingDown,
  ) {
    // When content is moving down, hide the bar
    if (isContentMovingDown && !_isScrollingDown) {
      _isScrollingDown = true;
      _isOnTop = false;
      hideBottomBar();
    }

    // When content is moving up, show the bar unless prevented by the showBarOnTopOnly property
    var shouldShowBar = !widget.showBarAtScrollEdgeOnly || isAtScrollEdge;
    if (isContentMovingUp && _isScrollingDown && shouldShowBar) {
      _isScrollingDown = false;
      _isOnTop = true;
      showBottomBar();
    }
  }

  @override
  void didChangeMetrics() {
    if (!widget.hideOnVirtualKeyboard) return;

    final viewInsets = WidgetsBinding.instance.platformDispatcher.views.first.viewInsets;
    final keyboardHeight = viewInsets.bottom;
    final bool isKeyboardActive = keyboardHeight > 0;

    if (isKeyboardActive == _isVirtualKeyboardVisible) return;

    setState(() {
      _isVirtualKeyboardVisible = isKeyboardActive;
    });

    if (isKeyboardActive) {
      hideBottomBar();
    } else {
      // Show the bottom bar again only if the scroll position meets the criteria
      // defined by `showBarAtScrollEdgeOnly` property.
      if (!widget.showBarAtScrollEdgeOnly || _isAtScrollEdge()) {
        showBottomBar();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollBottomBarController.removeListener(() {});
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var iconHiddenOnVirtualKeyboard = widget.hideOnVirtualKeyboard && _isVirtualKeyboardVisible;

    return Stack(
      fit: widget.fit,
      alignment: widget.alignment,
      clipBehavior: widget.clip,
      children: [
        BottomBarScrollControllerProvider(
          scrollController: _scrollBottomBarController,
          child: widget.body(context, _scrollBottomBarController),
        ),
        if (widget.showIcon && !iconHiddenOnVirtualKeyboard)
          Align(
            alignment: widget.barAlignment,
            child: Padding(
              padding: EdgeInsets.all(widget.offset),
              child: AnimatedOpacity(
                duration: widget.duration,
                curve: widget.curve,
                opacity: _isOnTop == true ? 0 : 1,
                child: Transform.translate(
                  offset: widget.iconOffset,
                  child: AnimatedContainer(
                    duration: widget.duration,
                    curve: widget.curve,
                    width: _isOnTop == true ? 0 : widget.iconWidth,
                    height: _isOnTop == true ? 0 : widget.iconHeight,
                    decoration:
                        widget.iconDecoration ??
                        BoxDecoration(color: widget.barColor, shape: BoxShape.circle),
                    padding: EdgeInsets.zero,
                    margin: EdgeInsets.zero,
                    child: ClipOval(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            _scrollBottomBarController
                                .animateTo(
                                  (!widget.scrollOpposite)
                                      ? _scrollBottomBarController.position.minScrollExtent
                                      : _scrollBottomBarController.position.maxScrollExtent,
                                  duration: widget.duration,
                                  curve: widget.curve,
                                )
                                .then((value) {
                                  if (mounted) {
                                    setState(() {
                                      _isOnTop = true;
                                      _isScrollingDown = false;
                                    });
                                  }
                                  showBottomBar();
                                });
                          },
                          child: () {
                            final iconBuilder = widget.icon;
                            if (iconBuilder != null) {
                              return iconBuilder(
                                _isOnTop == true ? 0 : widget.iconWidth / 2,
                                _isOnTop == true ? 0 : widget.iconHeight / 2,
                              );
                            } else {
                              return Center(
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  onPressed: null,
                                  icon: Icon(
                                    Icons.arrow_upward_rounded,
                                    color: Colors.white,
                                    size: _isOnTop == true ? 0 : widget.iconWidth / 2,
                                  ),
                                ),
                              );
                            }
                          }(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        Align(
          alignment: widget.barAlignment,
          child: Padding(
            padding: EdgeInsets.all(widget.offset),
            child: SlideTransition(
              position: _offsetAnimation,
              child: Container(
                width: widget.width,
                decoration:
                    widget.barDecoration ??
                    BoxDecoration(color: widget.barColor, borderRadius: widget.borderRadius),
                child: Material(
                  color: widget.barColor,
                  borderRadius: widget.borderRadius,
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
