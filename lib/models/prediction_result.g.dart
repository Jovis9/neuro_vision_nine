// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prediction_result.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PredictionResultAdapter extends TypeAdapter<PredictionResult> {
  @override
  final int typeId = 0;

  @override
  PredictionResult read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PredictionResult(
      predictedClass: fields[0] as String,
      confidence: fields[1] as double,
      allScores: (fields[2] as List).cast<double>(),
      inferenceTimeMs: fields[3] as int,
      timestamp: fields[4] as DateTime,
      imagePath: fields[5] as String?,
      moduleType: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, PredictionResult obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.predictedClass)
      ..writeByte(1)
      ..write(obj.confidence)
      ..writeByte(2)
      ..write(obj.allScores)
      ..writeByte(3)
      ..write(obj.inferenceTimeMs)
      ..writeByte(4)
      ..write(obj.timestamp)
      ..writeByte(5)
      ..write(obj.imagePath)
      ..writeByte(6)
      ..write(obj.moduleType);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PredictionResultAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
