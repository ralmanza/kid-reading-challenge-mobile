import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class TipsSection extends StatelessWidget {

  const TipsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.brightBlue.withValues(alpha: 0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSection(
              "📝 Consejos para tu resumen:",
              [
                "Escribe con letra clara y legible",
                "La foto esté bien iluminada",
                "Sea tu resumen escrito a mano",
                "Asegúrate de que las fotos estén bien iluminadas",
                "Si tu resumen tiene varias páginas, sube todas las fotos(Máximo 5 fotos)",
              ],
              AppColors.brightBlue,
              context),
          const SizedBox(height: 16),
          _buildSection(
              "❌ NO subas:",
              [
                'Selfies o fotos personales',
                'Capturas de pantalla',
                'Fotos de otros documentos',
                'Imágenes muy oscuras',
                'Fotos borrosas',
              ],
              AppColors.error,
              context),

        ],
      ),
    );
  }

  Widget _buildSection(String title, List<String> items, Color color, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((tip) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '• ',
                style: TextStyle(
                  color: AppColors.brightBlue,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Expanded(
                child: Text(
                  tip,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }
}
