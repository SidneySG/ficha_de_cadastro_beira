import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

enum DrawingState {
  initial,
  drawingParcel,
  parcelFinished,
  drawingBuilding,
  finished,
}

class DrawingPanel extends StatefulWidget {
  final List<LatLng> currentPolygon;
  final Function(LatLng) onAddPoint;
  final Function() onUndo;
  // final Function(DrawingState nextState) onFinish;
  final Function() onFinish;
  final Function() onClear;
  final Function() onClose;
  final DrawingState currentDrawingState;
  final ScrollController? scrollController;

  const DrawingPanel({
    Key? key,
    required this.currentPolygon,
    required this.onAddPoint,
    required this.onUndo,
    required this.onFinish,
    required this.onClear,
    required this.onClose,
    required this.currentDrawingState,
    this.scrollController,
  }) : super(key: key);

  @override
  _DrawingPanelState createState() => _DrawingPanelState();
}

class _DrawingPanelState extends State<DrawingPanel> {
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lngController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isExpanded = true;
  DrawingState get _currentState => widget.currentDrawingState;
  
  bool _showAreaWarning = false;
  double _currentArea = 0.0;


  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            blurRadius: 20,
            color: Colors.black26,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildHeader(),
          if (_isExpanded) _buildContent(),
          if (_showAreaWarning) _buildAreaWarning(),
        ],
      ),
    );
  }

  void _calculateCurrentArea() {
    if (widget.currentPolygon.length >= 3) {
      try {
        _currentArea = _calculatePolygonArea(widget.currentPolygon);
        setState(() {
          _showAreaWarning = _currentArea < (_getMinAreaRequired());
        });
      } catch (e) {
        _currentArea = 0.0;
        _showAreaWarning = false;
      }
    } else {
      _currentArea = 0.0;
      _showAreaWarning = false;
    }
  }

  double _getMinAreaRequired() {
    // Se estiver desenhando Parcela, min 50m², se Edifício, min 10m²
    return (_currentState == DrawingState.drawingParcel) ? 50.0 : 10.0;
  }

  double _calculatePolygonArea(List<LatLng> polygon) {
    if (polygon.length < 3) return 0.0;
    
    double area = 0.0;
    for (int i = 0; i < polygon.length; i++) {
      final j = (i + 1) % polygon.length;
      area += polygon[i].latitude * polygon[j].longitude;
      area -= polygon[j].latitude * polygon[i].longitude;
    }
    
    area = area.abs() / 2.0;
    // Converter para metros quadrados (aproximação)
    // 1 grau de latitude é aproximadamente 111.32 km
    // 1 grau de longitude varia, mas 111.32 km é uma aproximação no equador
    // Uma conversão mais precisa exigiria a latitude média do polígono.
    // Usando uma constante de conversão simplificada:
    return area * 111319.9 * 111319.9;
  }

  Widget _buildAreaWarning() {
    final minArea = _getMinAreaRequired();
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        border: Border.all(color: Colors.orange),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: Colors.orange, size: 16),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Área muito pequena: ${_currentArea.toStringAsFixed(1)} m² (mín: ${minArea.toInt()} m²)',
              style: TextStyle(fontSize: 12, color: Colors.orange[800]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPolygonPreview() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateCurrentArea();
    });

    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.polyline, color: Colors.green, size: 18),
                SizedBox(width: 8),
                Text(
                  'Visualização do Polígono:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 8),
            
            if (widget.currentPolygon.isEmpty)
              Container(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    'Nenhum ponto adicionado ainda\nToque no mapa ou adicione coordenadas',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              Container(
                height: 120,
                child: ListView.builder(
                  itemCount: widget.currentPolygon.length,
                  itemBuilder: (context, index) {
                    final point = widget.currentPolygon[index];
                    return ListTile(
                      dense: true,
                      leading: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      title: Text(
                        'Ponto ${index + 1}',
                        style: TextStyle(fontSize: 12),
                      ),
                      subtitle: Text(
                        '${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}',
                        style: TextStyle(fontSize: 10),
                      ),
                      trailing: index == widget.currentPolygon.length - 1
                          ? IconButton(
                              icon: Icon(Icons.undo, size: 16, color: Colors.orange),
                              onPressed: widget.onUndo,
                              tooltip: 'Remover último ponto',
                            )
                          : null,
                    );
                  },
                ),
              ),
            
            // Estatísticas
            if (widget.currentPolygon.isNotEmpty) ...[
              Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('Total de Pontos', '${widget.currentPolygon.length}'),
                  _buildStatItem('Área', '${_currentArea.toStringAsFixed(1)} m²'),
                  _buildStatItem('Status', _getStatusText()),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 10, color: Colors.grey),
        ),
        Text(
          value,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return GestureDetector(
      onTap: () => setState(() => _isExpanded = !_isExpanded),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Row(
          children: [
            Icon(
              _currentState == DrawingState.drawingParcel ? Icons.landscape : Icons.home,
              color: Colors.blue[700],
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getTitleText(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[700],
                    ),
                  ),
                  Text(
                    '${widget.currentPolygon.length} pontos adicionados',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue[600],
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                // Indicador de status
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusText(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                IconButton(
                  icon: Icon(
                    _isExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up,
                    color: Colors.blue[700],
                  ),
                  onPressed: () => setState(() => _isExpanded = !_isExpanded),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: Colors.blue[700]),
                  onPressed: widget.onClose,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Expanded(
      child: SingleChildScrollView(
        controller: widget.scrollController,
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildContextualInstructions(),
            SizedBox(height: 16),
            _buildPolygonPreview(),
            SizedBox(height: 16),
            _buildCoordinateForm(),
            SizedBox(height: 16),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildCoordinateForm() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.edit_location, color: Colors.purple, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Adicionar Coordenadas Manuais:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _latController,
                      decoration: InputDecoration(
                        labelText: 'Latitude',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.north, size: 18),
                        hintText: 'Ex: -19.831329',
                      ),
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      validator: (value) => _validateCoordinate(value, 'Latitude', -90, 90),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _lngController,
                      decoration: InputDecoration(
                        labelText: 'Longitude',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.east, size: 18),
                        hintText: 'Ex: 34.861873',
                      ),
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      validator: (value) => _validateCoordinate(value, 'Longitude', -180, 180),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _addManualPoint,
                  icon: Icon(Icons.add_circle, size: 18),
                  label: Text('Adicionar Ponto às Coordenadas'),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.build, color: Colors.orange, size: 18),
                SizedBox(width: 8),
                Text(
                  'Ações:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 12),
            
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.onClear,
                    icon: Icon(Icons.cleaning_services, size: 18),
                    label: Text('Limpar Tudo'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: widget.onUndo,
                    icon: Icon(Icons.undo, size: 18),
                    label: Text('Desfazer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _canFinish() ? _handleFinish : null,
                icon: Icon(Icons.check_circle, size: 18),
                label: Text(
                  _getFinishButtonText(),
                  style: TextStyle(fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  disabledBackgroundColor: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContextualInstructions() {
    String instructions = '';
    
    if (_currentState == DrawingState.parcelFinished) {
      instructions = 'Parcela desenhada! Agora, toque no mapa para começar a desenhar o Edifício.';
    } else if (_currentState == DrawingState.finished) {
      instructions = 'Desenho de Parcela e Edifício concluído.';
    } else if (widget.currentPolygon.isEmpty) {
      instructions = 'Toque no mapa para adicionar o primeiro ponto da ${_currentState == DrawingState.drawingParcel ? 'Parcela' : 'Edifício'}';
    } else if (widget.currentPolygon.length == 1) {
      instructions = 'Toque no mapa para adicionar o segundo ponto';
    } else if (widget.currentPolygon.length == 2) {
      instructions = 'Toque no mapa para adicionar mais pontos ou finalize com 3 pontos';
    } else {
      instructions = 'Continue adicionando pontos ou clique em Finalizar';
    }
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.tips_and_updates, size: 16, color: Colors.blue),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              instructions,
              style: TextStyle(fontSize: 12, color: Colors.blue[700]),
            ),
          ),
        ],
      ),
    );
  }

  String? _validateCoordinate(String? value, String field, double min, double max) {
    if (value == null || value.isEmpty) {
      return '$field é obrigatória';
    }
    
    try {
      final coord = double.parse(value);
      if (coord < min || coord > max) {
        return '$field deve estar entre $min e $max';
      }
    } catch (e) {
      return '$field deve ser um número válido';
    }
    
    return null;
  }

  void _addManualPoint() {
    if (_formKey.currentState?.validate() ?? false) {
      try {
        final lat = double.parse(_latController.text.trim());
        final lng = double.parse(_lngController.text.trim());
        
        widget.onAddPoint(LatLng(lat, lng));
        _latController.clear();
        _lngController.clear();
        
        // Mostrar feedback visual
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ponto adicionado com sucesso!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
        
        FocusScope.of(context).unfocus();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao processar coordenadas: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getFinishButtonText() {
    final type = _currentState == DrawingState.drawingParcel ? 'Parcela' : 'Edifício';
    return 'Finalizar $type (${widget.currentPolygon.length}/3)';
  }

  bool _canFinish() {
    return widget.currentPolygon.length >= 3 && 
           (_currentState == DrawingState.drawingParcel || _currentState == DrawingState.drawingBuilding);
  }

  void _handleFinish() {
    if (!_canFinish()) return;

    DrawingState nextState;
    if (_currentState == DrawingState.drawingParcel) {
      nextState = DrawingState.parcelFinished;
    } else if (_currentState == DrawingState.drawingBuilding) {
      nextState = DrawingState.finished;
    } else {
      return;
    }

    // widget.onFinish(nextState);
    widget.onFinish();
  }

  Color _getStatusColor() {
    if (widget.currentPolygon.length < 3) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  String _getStatusText() {
    if (widget.currentPolygon.isEmpty) {
      return 'Vazio';
    } else if (widget.currentPolygon.length < 3) {
      return 'Incompleto';
    } else {
      return 'Pronto';
    }
  }

  String _getTitleText() {
    switch (_currentState) {
      case DrawingState.drawingParcel:
        return 'Desenhando Parcela';
      case DrawingState.drawingBuilding:
        return 'Desenhando Edifício';
      case DrawingState.parcelFinished:
        return 'Parcela Finalizada';
      case DrawingState.finished:
        return 'Desenho Completo';
      case DrawingState.initial:
      default:
        return 'Modo de Desenho';
    }
  }

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }
}
