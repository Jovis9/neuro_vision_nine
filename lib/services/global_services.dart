// lib/services/global_services.dart
// Instances globales des services IA (singletons)
// Ces objets peuvent être consommés depuis n'importe quel écran.

import 'cnn_classifier.dart';
import 'lstm_predictor.dart';

final CnnClassifier globalCnnClassifier = CnnClassifier();
final LstmPredictor globalLstmPredictor = LstmPredictor();
