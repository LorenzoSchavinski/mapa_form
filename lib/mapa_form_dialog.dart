import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'monitored_point.dart';

class PontoFormDialog extends StatefulWidget {
  final MonitoredPoint? pointForEdit;
  final LatLng? clickedPosition;

  const PontoFormDialog({super.key, this.pointForEdit, this.clickedPosition});

  @override
  State<PontoFormDialog> createState() => _PontoFormDialogState();
}

class _PontoFormDialogState extends State<PontoFormDialog> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String _type = 'Ponto Fixo';
  bool _active = false;

  @override
  void initState() {
    super.initState();
    if (widget.pointForEdit != null) {
      _titleController.text = widget.pointForEdit!.title;
      _descController.text = widget.pointForEdit!.description;
      _type = widget.pointForEdit!.type;
      _active = widget.pointForEdit!.active;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: TextField(
        controller: _titleController,
        style: const TextStyle(
          fontSize: 20,
          //fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(hintText: "Title..."),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _descController,
            decoration: const InputDecoration(labelText: "Description"),
          ),
          const SizedBox(height: 10),
          DropdownButton<String>(
            value: _type,
            isExpanded: true,
            items: ['Ponto Fixo', 'Estacionamento', 'Manutenção']
                .map(
                  (String item) =>
                      DropdownMenuItem(value: item, child: Text(item)),
                )
                .toList(),
            onChanged: (String? novoValor) {
              setState(() {
                _type = novoValor!;
              });
            },
          ),
          CheckboxListTile(
            title: const Text("Active"),
            value: _active,
            onChanged: (bool? novoValor) {
              setState(() {
                _active = novoValor!;
              });
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () {
            final pontoRetorno = MonitoredPoint(
              position:
                  widget.pointForEdit?.position ?? widget.clickedPosition!,
              title: _titleController.text,
              description: _descController.text,
              type: _type,
              active: _active,
            );

            Navigator.pop(context, pontoRetorno);
          },
          child: const Text("Save"),
        ),
      ],
    );
  }
}
