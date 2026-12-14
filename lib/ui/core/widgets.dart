export 'package:material_ui/material_ui.dart';
export 'package:flutter_riverpod/flutter_riverpod.dart';
export 'package:stenofit/domain/models/diary.dart';

export 'design.dart';
export 'journal_view_model.dart';

String counted(int count, String noun) =>
    "$count $noun${count == 1 ? '' : 's'}";
