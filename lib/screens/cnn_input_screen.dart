// lib/screens/cnn_input_screen.dart

import 'dart:async';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/global_services.dart';
import '../services/cnn_classifier.dart';
import '../theme/app_theme.dart';
import '../widgets/result_bar_widget.dart';
import 'cnn_result_screen.dart';

class CnnInputScreen extends StatefulWidget {
  const CnnInputScreen({super.key});

  @override
  State<CnnInputScreen> createState() => _CnnInputScreenState();
}

class _CnnInputScreenState extends State<CnnInputScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _urlController = TextEditingController();
  final CnnClassifier _classifier = globalCnnClassifier;

  File? _selectedFile;
  bool _isLoading = false;
  bool _urlIsValid = false;

  @override
  void initState() {
    super.initState();
    _urlController.addListener(_validateUrl);
    if (!_classifier.isLoaded) {
      _classifier.loadModel().catchError((_) {});
    }
  }

  @override
  void dispose() {
    _urlController.removeListener(_validateUrl);
    _urlController.dispose();
    super.dispose();
  }

  void _validateUrl() {
    final url = _urlController.text.trim();
    final uri = Uri.tryParse(url);
    final isValid = uri != null && uri.hasScheme && uri.hasAuthority;
    setState(() {
      _urlIsValid = url.isNotEmpty &&
          isValid &&
          (url.startsWith('http://') || url.startsWith('https://'));
      if (_urlIsValid) _selectedFile = null;
    });
  }

  Future<File> _downloadImageFromUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      throw const FormatException('URL invalide');
    }
    if (Platform.isIOS && uri.scheme == 'http') {
      throw const FormatException(
        'Sur iOS, utilisez un lien HTTPS (http est bloque par securite).',
      );
    }
    final response = await http.get(uri).timeout(
          const Duration(seconds: 15),
          onTimeout: () => throw Exception('Délai de téléchargement dépassé'),
        );
    if (response.statusCode != 200) {
      throw Exception('Échec du téléchargement : code ${response.statusCode}');
    }
    final contentType = response.headers['content-type'] ?? '';
    final looksLikeImagePath = uri.path.toLowerCase().endsWith('.jpg') ||
        uri.path.toLowerCase().endsWith('.jpeg') ||
        uri.path.toLowerCase().endsWith('.png') ||
        uri.path.toLowerCase().endsWith('.webp') ||
        uri.path.toLowerCase().endsWith('.gif');
    if (!contentType.startsWith('image/') && !looksLikeImagePath) {
      throw const FormatException('Le lien ne contient pas une image valide');
    }
    final tempFile = File(
      '${Directory.systemTemp.path}/neurovision_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await tempFile.writeAsBytes(response.bodyBytes);
    return tempFile;
  }

  void _showErrorSnackBar(String message, {bool withRetry = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins(fontSize: 13)),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 5),
        action: withRetry
            ? SnackBarAction(
                label: 'Réessayer',
                textColor: Colors.white,
                onPressed: _analyzeImage,
              )
            : SnackBarAction(
                label: 'Fermer',
                textColor: Colors.white,
                onPressed: () =>
                    ScaffoldMessenger.of(context).hideCurrentSnackBar(),
              ),
      ),
    );
  }

  /// Affiche un dialog pour rediriger vers les paramètres système
  Future<void> _showSettingsDialog(String reason) async {
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Permission requise',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          reason,
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Annuler',
              style: GoogleFonts.poppins(color: AppColors.textMuted),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              await openAppSettings();
            },
            icon: const Icon(Icons.settings_outlined, size: 16),
            label: const Text('Ouvrir paramètres'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  /// Gestion complète de la permission caméra avec redirection paramètres
  Future<bool> _requestCameraPermission() async {
    // Windows/Linux/macOS : pas de permission à demander
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      return true;
    }

    var status = await Permission.camera.status;

    if (status.isGranted) return true;

    if (status.isPermanentlyDenied) {
      await _showSettingsDialog(
        'La permission caméra a été refusée définitivement. '
        'Ouvrez les paramètres de l\'application pour l\'activer.',
      );
      return false;
    }

    // Première demande
    status = await Permission.camera.request();

    if (status.isGranted) return true;

    if (status.isPermanentlyDenied) {
      await _showSettingsDialog(
        'Permission caméra refusée. '
        'Activez-la dans les paramètres pour prendre des photos.',
      );
      return false;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Permission caméra refusée.',
            style: GoogleFonts.poppins(fontSize: 13),
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        ),
      );
    }
    return false;
  }

  bool _isPermissionAccepted(PermissionStatus status) {
    return status.isGranted || status.isLimited;
  }

  Future<bool> _requestGalleryPermission() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      return true;
    }

    // iOS: "Photos" ; Android: tente Photos puis Storage selon version OS.
    var photosStatus = await Permission.photos.status;
    if (!_isPermissionAccepted(photosStatus)) {
      photosStatus = await Permission.photos.request();
    }
    if (_isPermissionAccepted(photosStatus)) return true;

    var storageStatus = await Permission.storage.status;
    if (!_isPermissionAccepted(storageStatus)) {
      storageStatus = await Permission.storage.request();
    }
    if (_isPermissionAccepted(storageStatus)) return true;

    if (photosStatus.isPermanentlyDenied || storageStatus.isPermanentlyDenied) {
      await _showSettingsDialog(
        'La permission de galerie est desactivee. '
        'Activez-la dans les parametres pour choisir une image.',
      );
      return false;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Permission galerie refusée.',
            style: GoogleFonts.poppins(fontSize: 13),
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        ),
      );
    }
    return false;
  }

  Future<void> _pickFromCamera() async {
    try {
      if (!kIsWeb) {
        final granted = await _requestCameraPermission();
        if (!granted) return;
      }

      final xFile = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 90,
      );

      if (xFile != null && mounted) {
        setState(() {
          _selectedFile = File(xFile.path);
          _urlController.clear();
        });
      }
    } catch (e) {
      _showErrorSnackBar('Impossible d\'accéder à la caméra : ${e.toString()}');
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      if (!kIsWeb) {
        final granted = await _requestGalleryPermission();
        if (!granted) return;
      }
      final xFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 90,
      );
      if (xFile != null && mounted) {
        setState(() {
          _selectedFile = File(xFile.path);
          _urlController.clear();
        });
      }
    } catch (e) {
      _showErrorSnackBar(
          'Impossible d\'accéder à la galerie : ${e.toString()}');
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedFile == null && !_urlIsValid) {
      _showErrorSnackBar(
          'Veuillez sélectionner une image ou entrer une URL valide.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      File inputFile;
      if (_selectedFile != null) {
        inputFile = _selectedFile!;
      } else {
        inputFile = await _downloadImageFromUrl(_urlController.text.trim());
      }

      final result = await _classifier.classify(inputFile);

      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CnnResultScreen(
              result: result,
              imageFile: inputFile,
            ),
          ),
        );
      }
    } on FormatException catch (e) {
      _showErrorSnackBar('Erreur : ${e.message}', withRetry: true);
    } on SocketException {
      _showErrorSnackBar('Erreur réseau : impossible de télécharger l\'image.',
          withRetry: true);
    } on TimeoutException {
      _showErrorSnackBar('Délai dépassé lors du téléchargement de l\'image.',
          withRetry: true);
    } catch (e) {
      _showErrorSnackBar('Erreur d\'analyse : ${e.toString()}',
          withRetry: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  bool get _hasImage => _selectedFile != null || _urlIsValid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Classification CNN'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImagePreview(),
                const SizedBox(height: 20),
                Text(
                  'Options d\'entrée image',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildCameraButton()),
                    const SizedBox(width: 12),
                    Expanded(child: _buildGalleryButton()),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    hintText: 'https://...',
                    labelText: 'Ou entrer une URL d\'image',
                    prefixIcon: const Icon(
                      Icons.link,
                      color: AppColors.textMuted,
                    ),
                    suffixIcon: _urlIsValid
                        ? const Icon(Icons.check_circle,
                            color: AppColors.success)
                        : null,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _hasImage && !_isLoading ? _analyzeImage : null,
                  style: ElevatedButton.styleFrom(
                    disabledBackgroundColor:
                        AppColors.textMuted.withValues(alpha: 0.3),
                  ),
                  child: const Text('Analyser l\'image'),
                ),
                if (!_hasImage) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Sélectionnez une image pour activer l\'analyse',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_isLoading) const LoadingOverlay(),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFE3F2FD),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primaryLight.withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.hardEdge,
        child: _buildPreviewContent(),
      ),
    );
  }

  Widget _buildPreviewContent() {
    if (_selectedFile != null) {
      return Image.file(_selectedFile!, fit: BoxFit.cover);
    }
    if (_urlIsValid) {
      return CachedNetworkImage(
        imageUrl: _urlController.text.trim(),
        fit: BoxFit.cover,
        placeholder: (context, url) => const Center(
          child: CircularProgressIndicator(color: AppColors.secondary),
        ),
        errorWidget: (context, url, error) => const Center(
          child: Icon(Icons.broken_image_outlined,
              size: 40, color: AppColors.textMuted),
        ),
      );
    }
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.image_outlined, size: 48, color: AppColors.textMuted),
          SizedBox(height: 8),
          Text(
            'Aucune image sélectionnée',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraButton() {
    return ElevatedButton.icon(
      onPressed: _pickFromCamera,
      icon: const Icon(Icons.videocam_outlined, size: 20),
      label: const Text('Photo'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }

  Widget _buildGalleryButton() {
    return ElevatedButton.icon(
      onPressed: _pickFromGallery,
      icon: const Icon(Icons.photo_library_outlined, size: 20),
      label: const Text('Galerie'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.secondary,
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }
}
