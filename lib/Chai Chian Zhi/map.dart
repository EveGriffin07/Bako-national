import 'package:flutter/material.dart';

class MapPage extends StatefulWidget {
  @override
  _MapPageState createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final TransformationController _controller = TransformationController();
  double _scale = 1.0;
  static const double _minScale = 0.5;
  static const double _maxScale = 4.0;

  void _zoomIn() {
    setState(() {
      _scale = (_scale * 1.25).clamp(_minScale, _maxScale);
      final RenderBox renderBox = context.findRenderObject() as RenderBox;
      final Size size = renderBox.size;
      final double centerX = size.width / 2;
      final double centerY = size.height / 2;

      // Translate to center, scale, then translate back
      Matrix4 newMatrix = Matrix4.identity()
        ..translate(centerX, centerY)
        ..scale(_scale)
        ..translate(-centerX, -centerY);

      _controller.value = newMatrix;
    });
  }

  void _zoomOut() {
    setState(() {
      _scale = (_scale / 1.25).clamp(_minScale, _maxScale);
      final RenderBox renderBox = context.findRenderObject() as RenderBox;
      final Size size = renderBox.size;
      final double centerX = size.width / 2;
      final double centerY = size.height / 2;

      // Translate to center, scale, then translate back
      Matrix4 newMatrix = Matrix4.identity()
        ..translate(centerX, centerY)
        ..scale(_scale)
        ..translate(-centerX, -centerY);

      _controller.value = newMatrix;
    });
  }

  void _reset() {
    setState(() {
      _scale = 1.0;
      _controller.value = Matrix4.identity();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[100],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Text(
              'Map',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.green[900], // Deep forest green
                fontFamily: 'Roboto',
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              child: InteractiveViewer(
                transformationController: _controller,
                minScale: _minScale,
                maxScale: _maxScale,
                boundaryMargin: EdgeInsets.all(20.0),
                onInteractionEnd: (_) {
                  setState(() {
                    _scale = _controller.value.getMaxScaleOnAxis();
                  });
                },
                child: Image.asset(
                  'assets/images/bako_map.jpg',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 120.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Tooltip(
              message: 'Zoom In',
              child: FloatingActionButton(
                onPressed: _zoomIn,
                backgroundColor: Theme.of(context).primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                mini: true,
                child: Text(
                  '+',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(height: 4),
            Tooltip(
              message: 'Zoom Out',
              child: FloatingActionButton(
                onPressed: _zoomOut,
                backgroundColor: Theme.of(context).primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                mini: true,
                child: Text(
                  '−',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(height: 4),
            Tooltip(
              message: 'Reset',
              child: FloatingActionButton(
                onPressed: _reset,
                backgroundColor: Theme.of(context).primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                mini: true,
                child: Icon(Icons.refresh, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}