import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/prediccion.dart';

class WhatsappService {
  const WhatsappService();

  Future<void> compartirPrediccion(Prediccion? prediccion) async {
    if (prediccion == null) {
      return;
    }

    final formatter = DateFormat('HH:mm');
    final text = Uri.encodeComponent(
      '''
Parada de casa

Proximo autobus (aprox.):
${prediccion.ruta.etiqueta}: ~${formatter.format(prediccion.horaEstimada)} (+/-${prediccion.margenMinutos} min) - ${prediccion.confianzaPorcentaje}% confianza

${prediccion.mensajeContexto}
''',
    );

    await launchUrl(
      Uri.parse('https://wa.me/?text=$text'),
      mode: LaunchMode.externalApplication,
    );
  }
}
