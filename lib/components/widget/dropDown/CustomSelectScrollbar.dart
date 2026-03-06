import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:ionicons/ionicons.dart';

const double _kScrollbarThickness = 12.0;

class MyScrollbarContent extends StatefulWidget {
  final Widget child;
  final ScrollController? scrollController;
  final double height;

  const MyScrollbarContent({
    Key? key,
    required this.child,
    this.scrollController,
    required this.height,
  }) : super(key: key);

  @override
  _MyScrollbarContentState createState() => _MyScrollbarContentState();
}

class _MyScrollbarContentState extends State<MyScrollbarContent> {
  ScrollbarPainter? _scrollbarPainter;
  ScrollController? _scrollController;
  Orientation? _orientation;

  @override
  void initState() {
    super.initState();
    _scrollController = widget.scrollController ?? ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController!.hasClients) {
        _updateScrollPainter(_scrollController!.position);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scrollbarPainter = _buildMaterialScrollbarPainter();
  }

  @override
  void dispose() {
    _scrollbarPainter?.dispose();
    super.dispose();
  }

  ScrollbarPainter _buildMaterialScrollbarPainter() {
    return ScrollbarPainter(
      color: DefaultAppTheme.baseColor,
      textDirection: Directionality.of(context),
      thickness: _kScrollbarThickness,
      radius: Radius.circular(20),
      fadeoutOpacityAnimation: const AlwaysStoppedAnimation<double>(1.0),
      padding: EdgeInsets.only(top: 15, right: 15, bottom: 5, left: 5),
    );
  }

  bool _updateScrollPainter(ScrollMetrics position) {
    _scrollbarPainter?.update(
      position,
      position.axisDirection,
    );
    return false;
  }

  @override
  void didUpdateWidget(MyScrollbarContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_scrollController!.hasClients) {
      _updateScrollPainter(_scrollController!.position);
    }
  }

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        _orientation ??= orientation;
        if (orientation != _orientation) {
          _orientation = orientation;
          if (_scrollController!.hasClients) {
            _updateScrollPainter(_scrollController!.position);
          }
        }
        return NotificationListener<ScrollNotification>(
          onNotification: (notification) =>
              _updateScrollPainter(notification.metrics),
          child: CustomPaint(
            painter: _scrollbarPainter,
            child: widget.child,
          ),
        );
      },
    );
  }
}


class ExpandedSectionContent extends StatefulWidget {
  final Widget? child;
  final double maxHeight;
  final bool expand;

  ExpandedSectionContent({this.expand = false, this.child, required this.maxHeight});

  @override
  _ExpandedSectionContentState createState() => _ExpandedSectionContentState();
}

class _ExpandedSectionContentState extends State<ExpandedSectionContent>
    with SingleTickerProviderStateMixin {
  AnimationController? expandController;
  Animation<double>? animation;

  @override
  void initState() {
    super.initState();
    prepareAnimations();
    _runExpandCheck();
  }

  void prepareAnimations() {
    expandController =
        AnimationController(vsync: this, duration: Duration(milliseconds: 500));
    animation = CurvedAnimation(
      parent: expandController!,
      curve: Curves.fastOutSlowIn,
    );
  }

  void _runExpandCheck() {
    if (widget.expand) {
      expandController!.forward();
    } else {
      expandController!.reverse();
    }
  }

  @override
  void didUpdateWidget(ExpandedSectionContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    _runExpandCheck();
  }

  @override
  void dispose() {
    expandController!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
        axisAlignment: 1.0,
        sizeFactor: animation!,
        child: Container(
          padding: EdgeInsets.only(bottom: 5),
          constraints: BoxConstraints(
            
              minWidth: double.infinity,
              maxHeight: widget.maxHeight),
          child: Padding(
              padding: const EdgeInsets.only(bottom: 5), child: widget.child),
        ));
  }
}

// --- CustomSelectScrollbar (Novo Widget Combinado) ---

class CustomSelectScrollbar extends StatelessWidget {
  final String selectedText;
  final bool isExpanded;
  final VoidCallback onTap;
  final Widget child;
  final double maxHeight;
  final String? errorMessage;

  const CustomSelectScrollbar({
    Key? key,
    required this.selectedText,
    required this.isExpanded,
    required this.onTap,
    required this.child,
    required this.maxHeight,
    this.errorMessage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final hasError = errorMessage != null && errorMessage!.isNotEmpty;

    return Container(
       decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: DefaultAppTheme.bgInputColor,
                // border: hasError ? Border.all(color: Colors.red) : null,
              ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onTap,
            child: Container(
              height: height * 0.06,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: DefaultAppTheme.bgInputColor,
                border: hasError ? Border.all(color: Colors.red) : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      selectedText,
                      style: DefaultAppTheme().formInputTextStyle(),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    isExpanded ? Ionicons.chevron_up : Ionicons.chevron_down,
                    color: DefaultAppTheme.baseColor,
                  ),
                ],
              ),
            ),
          ),
          
          if (hasError)
            Padding(
              padding: const EdgeInsets.only(top: 4.0, left: 8.0),
              child: Text(
                errorMessage!,
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
      
          ExpandedSectionContent(
            expand: isExpanded,
            maxHeight: maxHeight,
            child: MyScrollbarContent(
              height: maxHeight,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
