import 'package:flutter/widgets.dart';

/// A widget declared outside of its stories file, using a [Text] to show
/// its [label] (see [DocExternalWidget.new]).
class DocExternalWidget extends StatelessWidget {
  const DocExternalWidget({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Text(label);
}
