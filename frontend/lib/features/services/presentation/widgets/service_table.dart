import 'package:material_ui/material_ui.dart';

import '../../domain/service_model.dart';

class ServiceTable extends StatelessWidget {
  final List<ServiceModel> services;
  final ValueChanged<ServiceModel> onEdit;
  final ValueChanged<ServiceModel> onToggleStatus;

  const ServiceTable({
    super.key,
    required this.services,
    required this.onEdit,
    required this.onToggleStatus,
  });

  String _formatRupiah(double price) {
    final value = price.toStringAsFixed(0);
    final formatted = value.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$formatted';
  }

  @override
  Widget build(BuildContext context) {
    if (services.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('Belum ada data layanan.'),
        ),
      );
    }

    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Nama Layanan')),
            DataColumn(label: Text('Harga')),
            DataColumn(label: Text('Satuan')),
            DataColumn(label: Text('Estimasi')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Aksi')),
          ],
          rows: services.map((service) {
            return DataRow(
              cells: [
                DataCell(
                  SizedBox(
                    width: 180,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (service.description?.isNotEmpty == true)
                          Text(
                            service.description!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    _formatRupiah(service.price),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                DataCell(Text(service.unit)),
                DataCell(Text('${service.estimatedDays} hari')),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: service.isActive
                          ? Colors.green.shade50
                          : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      service.isActive ? 'Aktif' : 'Nonaktif',
                      style: TextStyle(
                        color: service.isActive
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit layanan',
                        onPressed: () => onEdit(service),
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Color(0xFFC62828),
                        ),
                      ),
                      IconButton(
                        tooltip: service.isActive
                            ? 'Nonaktifkan layanan'
                            : 'Aktifkan layanan',
                        onPressed: () => onToggleStatus(service),
                        icon: Icon(
                          service.isActive ? Icons.toggle_on : Icons.toggle_off,
                          color: service.isActive ? Colors.green : Colors.grey,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
