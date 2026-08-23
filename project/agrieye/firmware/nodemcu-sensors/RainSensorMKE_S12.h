#ifndef RAIN_SENSOR_MKE_S12_H
#define RAIN_SENSOR_MKE_S12_H

#include <Arduino.h>

struct RainSensorReading {
  int raw;
  uint8_t wetnessPercent;
};

class RainSensorMKE_S12 {
 public:
  explicit RainSensorMKE_S12(uint8_t analogPin);

  void begin();
  bool setCalibration(int dryValue, int wetValue);
  void setSampleCount(uint8_t sampleCount);
  RainSensorReading read();

 private:
  static constexpr uint8_t kMaximumSampleCount = 32;

  int readFiltered();
  uint8_t percentFromRaw(int raw) const;

  uint8_t pin_;
  int dryValue_;
  int wetValue_;
  uint8_t sampleCount_;
};

#endif
