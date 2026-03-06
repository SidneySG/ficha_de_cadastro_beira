import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';

class MapLoadingWidget extends StatelessWidget {
  final String message;

  const MapLoadingWidget({
    Key? key,
    this.message = 'Carregando dados do mapa...',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildLoadingAnimation(),
          SizedBox(height: 24),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Isso pode levar alguns instantes',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingAnimation() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            // color: Colors.blue[50],
            color: DefaultAppTheme.baseOpacityColor,
            shape: BoxShape.circle,
          ),
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(DefaultAppTheme.baseColor),
            strokeWidth: 3,
          ),
        ),
        Icon(
          Icons.map_outlined,
          size: 32,
          color: DefaultAppTheme.baseColor,
        ),
      ],
    );
  }
}

// Widget para loading progressivo dos dados
class ProgressiveLoadingOverlay extends StatefulWidget {
  final int totalItems;
  final int loadedItems;
  final String message;

  const ProgressiveLoadingOverlay({
    Key? key,
    required this.totalItems,
    required this.loadedItems,
    this.message = 'Processando elementos...',
  }) : super(key: key);

  @override
  _ProgressiveLoadingOverlayState createState() => _ProgressiveLoadingOverlayState();
}

class _ProgressiveLoadingOverlayState extends State<ProgressiveLoadingOverlay> {
  @override
  Widget build(BuildContext context) {
    final progress = widget.totalItems > 0 ? widget.loadedItems / widget.totalItems : 0.0;

    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          width: 280,
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                blurRadius: 20,
                color: Colors.black26,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                value: progress,
                valueColor: AlwaysStoppedAnimation<Color>(DefaultAppTheme.baseColor),
                strokeWidth: 3,
              ),
              SizedBox(height: 16),
              Text(
                widget.message,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                '${widget.loadedItems}/${widget.totalItems}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
              SizedBox(height: 4),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(DefaultAppTheme.baseColor),
                minHeight: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }
}