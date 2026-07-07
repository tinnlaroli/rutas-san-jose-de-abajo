import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';

import '../../domain/models/prediccion.dart';

class HomeWidgetService {
  const HomeWidgetService();

  static const _androidWidgetName = 'RutasWidgetProvider';
  static const _androidButtonsWidgetName = 'RutasButtonsWidgetProvider';

  Future<void> actualizarWidgets(Prediccion? prediccion) async {
    if (prediccion == null) {
      return;
    }

    final formatter = DateFormat('HH:mm');
    await HomeWidget.saveWidgetData<String>('proxima_ruta', prediccion.ruta.etiqueta);
    await HomeWidget.saveWidgetData<String>(
      'proxima_hora',
      formatter.format(prediccion.horaEstimada),
    );
    await HomeWidget.saveWidgetData<int>('confianza', prediccion.confianzaPorcentaje);
    await HomeWidget.saveWidgetData<int>(
      'countdown_target',
      prediccion.horaEstimada.millisecondsSinceEpoch,
    );
    await HomeWidget.updateWidget(androidName: _androidWidgetName);
    await HomeWidget.updateWidget(androidName: _androidButtonsWidgetName);
  }
}
