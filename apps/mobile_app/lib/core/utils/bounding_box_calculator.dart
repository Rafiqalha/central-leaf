import 'package:flutter/material.dart';

class BoundingBoxCalculator {
  static Rect getRect(List<dynamic> normalizedBox, Size imageSize, Size renderSize) {
    if (normalizedBox.length != 4) return Rect.zero;
    
    // Normalized coordinates from YOLO are usually [x_min, y_min, x_max, y_max] between 0.0 and 1.0
    // Because the predict endpoint takes the image and returns these normalized coords directly.
    // Wait, predicting via YOLO might actually return absolute pixel values dependent on the input image tensor.
    // The prompt explicitly states: "The backend API returns YOLO bounding boxes in normalized coordinates [x_min, y_min, x_max, y_max] between 0.0 and 1.0."
    // So we use that exactly.
    
    double xMin = (normalizedBox[0] as num).toDouble();
    double yMin = (normalizedBox[1] as num).toDouble();
    double xMax = (normalizedBox[2] as num).toDouble();
    double yMax = (normalizedBox[3] as num).toDouble();

    // Mapping normalized to render screen size
    return Rect.fromLTRB(
      xMin * renderSize.width,
      yMin * renderSize.height,
      xMax * renderSize.width,
      yMax * renderSize.height,
    );
  }
}
