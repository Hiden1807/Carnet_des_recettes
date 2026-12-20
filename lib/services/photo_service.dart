import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// SERVICE : prend une photo avec la caméra.
/// Important : la photo prise par image_picker est dans un dossier TEMPORAIRE
/// que le système peut vider. On la copie donc dans le dossier de l'application
/// pour qu'elle reste après la fermeture de l'app.
class PhotoService {
  final ImagePicker _picker = ImagePicker();

  /// Renvoie le chemin définitif de la photo, ou null si l'utilisateur annule.
  Future<String?> takePhoto() async {
    final XFile? shot = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1280, // réduit la taille du fichier
      imageQuality: 80,
    );
    if (shot == null) return null;
    final dir = await getApplicationDocumentsDirectory();
    final fileName = 'plat_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final saved = await File(shot.path).copy(p.join(dir.path, fileName));
    return saved.path;
  }
}
