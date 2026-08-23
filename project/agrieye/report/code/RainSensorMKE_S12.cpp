#include "RainSensorMKE_S12.h"

namespace {
constexpr int kDefaultDryAdc = 4095;
constexpr int kDefaultWetAdc = 1500;
constexpr uint8_t kDefaultSampleCount = 10;
constexpr uint8_t kSampleSpacingMs = 5;
}

RainSensorMKE_S12::RainSensorMKE_S12(uint8_t analogPin)
    : pin_(analogPin),
      dryValue_(kDefaultDryAdc),
      wetValue_(kDefaultWetAdc),
      sampleCount_(kDefaultSampleCount) {}

void RainSensorMKE_S12::begin() {
  pinMode(pin_, INPUT);
#ifdef ARDUINO_ARCH_ESP32
  analogReadResolution(12);
  analogSetPinAttenuation(pin_, ADC_11db);
#endif
}

bool RainSensorMKE_S12::setCalibration(int dryValue, int wetValue) {
  if (dryValue == wetValue) return false;
  dryValue_ = dryValue;
  wetValue_ = wetValue;
  return true;
}

void RainSensorMKE_S12::setSampleCount(uint8_t sampleCount) {
  if (sampleCount == 0) sampleCount = 1;
  if (sampleCount > kMaximumSampleCount) {
    sampleCount = kMaximumSampleCount;
  }
  sampleCount_ = sampleCount;
}

int RainSensorMKE_S12::readFiltered() {
  uint32_t sum = 0;
  int minimum = 4095;
  int maximum = 0;

  for (uint8_t index = 0; index < sampleCount_; ++index) {
    const int sample = analogRead(pin_);
    sum += static_cast<uint32_t>(sample);
    if (sample < minimum) minimum = sample;
    if (sample > maximum) maximum = sample;
    if (index + 1 < sampleCount_) delay(kSampleSpacingMs);
  }

  // Trim one extreme at each end when possible. This rejects isolated ADC
  // spikes without allocating a sample array or changing the 500 ms schedule.
  if (sampleCount_ >= 3) {
    sum -= static_cast<uint32_t>(minimum + maximum);
    return static_cast<int>(sum / (sampleCount_ - 2));
  }
  return static_cast<int>(sum / sampleCount_);
}

uint8_t RainSensorMKE_S12::percentFromRaw(int raw) const {
  const long numerator = static_cast<long>(raw - dryValue_) * 100L;
  const long denominator = static_cast<long>(wetValue_ - dryValue_);
  long percent = numerator / denominator;
  if (percent < 0) percent = 0;
  if (percent > 100) percent = 100;
  return static_cast<uint8_t>(percent);
}

RainSensorReading RainSensorMKE_S12::read() {
  const int raw = readFiltered();
  return {raw, percentFromRaw(raw)};
}
