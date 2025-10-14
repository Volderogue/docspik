import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Widget pour gérer les photos dans la bulle Bilan
class PhotoManager extends StatefulWidget {
  final List<String> photoPaths;
  final Function(List<String>) onPhotosChanged;

  const PhotoManager({
    super.key,
    required this.photoPaths,
    required this.onPhotosChanged,
  });

  @override
  State<PhotoManager> createState() => _PhotoManagerState();
}

class _PhotoManagerState extends State<PhotoManager> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        await _saveImage(image.path);
      }
    } catch (e) {
      _showErrorSnackBar('Erreur lors de la sélection de l\'image: $e');
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        await _saveImage(image.path);
      }
    } catch (e) {
      _showErrorSnackBar('Erreur lors de la prise de photo: $e');
    }
  }

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        await _saveImage(result.files.single.path!);
      }
    } catch (e) {
      _showErrorSnackBar('Erreur lors de la sélection du fichier: $e');
    }
  }

  Future<void> _saveImage(String sourcePath) async {
    try {
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String photosDir = '${appDir.path}/bilan_photos';
      final Directory photosDirectory = Directory(photosDir);

      if (!await photosDirectory.exists()) {
        await photosDirectory.create(recursive: true);
      }

      final String fileName =
          'bilan_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String destinationPath = '$photosDir/$fileName';

      final File sourceFile = File(sourcePath);
      final File destinationFile = await sourceFile.copy(destinationPath);

      setState(() {
        widget.photoPaths.add(destinationFile.path);
        widget.onPhotosChanged(widget.photoPaths);
      });

      _showSuccessSnackBar('Photo ajoutée avec succès');
    } catch (e) {
      _showErrorSnackBar('Erreur lors de la sauvegarde: $e');
    }
  }

  void _removePhoto(int index) {
    setState(() {
      final String pathToRemove = widget.photoPaths[index];
      widget.photoPaths.removeAt(index);
      widget.onPhotosChanged(widget.photoPaths);

      // Supprimer le fichier du système
      try {
        File(pathToRemove).deleteSync();
      } catch (e) {
        print('Erreur lors de la suppression du fichier: $e');
      }
    });

    _showSuccessSnackBar('Photo supprimée');
  }

  void _viewPhoto(int index) {
    showDialog(
      context: context,
      builder:
          (context) => _PhotoViewer(
            imagePath: widget.photoPaths[index],
            onDelete: () {
              _removePhoto(index);
              Navigator.pop(context);
            },
          ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Titre et boutons d'action
        Row(
          children: [
            const Text(
              'Photos de biologie',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            // Bouton caméra
            IconButton(
              onPressed: _takePhoto,
              icon: const Icon(Icons.camera_alt),
              tooltip: 'Prendre une photo',
              style: IconButton.styleFrom(
                backgroundColor: Colors.blue.withOpacity(0.1),
              ),
            ),
            // Bouton galerie
            IconButton(
              onPressed: _pickImageFromGallery,
              icon: const Icon(Icons.photo_library),
              tooltip: 'Sélectionner depuis la galerie',
              style: IconButton.styleFrom(
                backgroundColor: Colors.green.withOpacity(0.1),
              ),
            ),
            // Bouton fichier
            IconButton(
              onPressed: _pickFile,
              icon: const Icon(Icons.upload_file),
              tooltip: 'Sélectionner un fichier',
              style: IconButton.styleFrom(
                backgroundColor: Colors.orange.withOpacity(0.1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Grille des miniatures
        if (widget.photoPaths.isNotEmpty) ...[
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1,
            ),
            itemCount: widget.photoPaths.length,
            itemBuilder: (context, index) {
              return _PhotoThumbnail(
                imagePath: widget.photoPaths[index],
                onTap: () => _viewPhoto(index),
                onDelete: () => _removePhoto(index),
              );
            },
          ),
        ] else ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[50],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.photo_camera_outlined,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 8),
                Text(
                  'Aucune photo ajoutée',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  'Utilisez les boutons ci-dessus pour ajouter des photos',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Widget pour afficher une miniature de photo
class _PhotoThumbnail extends StatelessWidget {
  final String imagePath;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PhotoThumbnail({
    required this.imagePath,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Stack(
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(imagePath),
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.broken_image, color: Colors.grey),
                  );
                },
              ),
            ),
            // Bouton de suppression
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: onDelete,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget pour visualiser une photo en plein écran
class _PhotoViewer extends StatelessWidget {
  final String imagePath;
  final VoidCallback onDelete;

  const _PhotoViewer({required this.imagePath, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      child: Stack(
        children: [
          // Image en plein écran
          Center(
            child: InteractiveViewer(
              child: Image.file(
                File(imagePath),
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Text(
                      'Erreur de chargement de l\'image',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                },
              ),
            ),
          ),
          // Bouton de fermeture
          Positioned(
            top: 16,
            right: 16,
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, color: Colors.white, size: 32),
            ),
          ),
          // Bouton de suppression
          Positioned(
            top: 16,
            left: 16,
            child: IconButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder:
                      (context) => AlertDialog(
                        title: const Text('Supprimer la photo'),
                        content: const Text(
                          'Êtes-vous sûr de vouloir supprimer cette photo ?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Annuler'),
                          ),
                          TextButton(
                            onPressed: () {
                              onDelete();
                              Navigator.pop(context);
                            },
                            child: const Text(
                              'Supprimer',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                );
              },
              icon: const Icon(Icons.delete, color: Colors.red, size: 32),
            ),
          ),
        ],
      ),
    );
  }
}
