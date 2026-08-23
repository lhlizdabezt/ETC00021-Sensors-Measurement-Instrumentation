#pragma once
#include <math.h>
#include <stddef.h>
#include <stdint.h>

constexpr int kAgriEyeInputWidth = 96;
constexpr int kAgriEyeInputHeight = 96;
constexpr int kAgriEyeInputChannels = 3;
constexpr int kAgriEyeClassCount = 38;

constexpr float kAgriEyeInputScale = 1.000000000000e+00f;
constexpr int kAgriEyeInputZeroPoint = -128;
constexpr float kAgriEyeOutputScale = 3.906250000000e-03f;
constexpr int kAgriEyeOutputZeroPoint = -128;

constexpr float kAgriEyeConfidenceThreshold = 0.700000f;
constexpr float kAgriEyeMarginThreshold = 0.100000f;
constexpr int kAgriEyeUnknownClass = -1;

// Giá trị khởi đầu. Firmware tự tăng arena nếu AllocateTensors() chưa đủ.
constexpr size_t kAgriEyeTensorArenaStartBytes = 524288u;

inline int8_t AgriEyeQuantizeRgb(uint8_t pixel) {
  int value = static_cast<int>(
    lroundf(static_cast<float>(pixel) / kAgriEyeInputScale)
  ) + kAgriEyeInputZeroPoint;
  if (value < -128) value = -128;
  if (value > 127) value = 127;
  return static_cast<int8_t>(value);
}

inline float AgriEyeDequantizeProbability(int8_t value) {
  return
    (static_cast<int>(value) - kAgriEyeOutputZeroPoint) *
    kAgriEyeOutputScale;
}
