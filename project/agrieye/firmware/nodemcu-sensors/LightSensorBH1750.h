#pragma once

#include <Arduino.h>
#include <Wire.h>

// Driver BH1750 tu viet cho do an; khong phu thuoc Arduino Library Manager.
class LightSensorBH1750 {
 public:
  explicit LightSensorBH1750(uint8_t address = 0x23);

  bool begin(TwoWire& wire, uint32_t retryIntervalMs = 10000);
  bool readLux(float& lux);
  bool ready() const;
  uint8_t address() const;

 private:
  bool ensureReady();
  bool configureContinuousHighResolution();
  bool writeCommand(uint8_t command);
  void markDisconnected();

  TwoWire* wire_;
  uint8_t address_;
  uint32_t retryIntervalMs_;
  uint32_t lastAttemptMs_;
  bool ready_;
};
