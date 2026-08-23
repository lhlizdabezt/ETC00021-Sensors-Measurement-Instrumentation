#include "LightSensorBH1750.h"

#include <math.h>

namespace {
constexpr uint8_t kPowerOnCommand = 0x01;
constexpr uint8_t kContinuousHighResolutionCommand = 0x10;
constexpr float kRawToLuxDivisor = 1.2f;
}

LightSensorBH1750::LightSensorBH1750(uint8_t address)
    : wire_(nullptr),
      address_(address),
      retryIntervalMs_(10000),
      lastAttemptMs_(0),
      ready_(false) {}

bool LightSensorBH1750::begin(TwoWire& wire, uint32_t retryIntervalMs) {
  wire_ = &wire;
  retryIntervalMs_ = retryIntervalMs;
  lastAttemptMs_ = millis();
  ready_ = configureContinuousHighResolution();
  return ready_;
}

bool LightSensorBH1750::readLux(float& lux) {
  lux = NAN;
  if (!ensureReady()) return false;

  const uint8_t received =
      wire_->requestFrom(address_, static_cast<uint8_t>(2));
  if (received != 2) {
    while (wire_->available()) wire_->read();
    markDisconnected();
    return false;
  }

  const uint16_t raw =
      (static_cast<uint16_t>(wire_->read()) << 8) |
      static_cast<uint16_t>(wire_->read());
  lux = static_cast<float>(raw) / kRawToLuxDivisor;
  return isfinite(lux);
}

bool LightSensorBH1750::ready() const { return ready_; }

uint8_t LightSensorBH1750::address() const { return address_; }

bool LightSensorBH1750::ensureReady() {
  if (ready_) return true;
  if (wire_ == nullptr) return false;

  const uint32_t now = millis();
  if (now - lastAttemptMs_ < retryIntervalMs_) return false;

  lastAttemptMs_ = now;
  ready_ = configureContinuousHighResolution();
  return ready_;
}

bool LightSensorBH1750::configureContinuousHighResolution() {
  if (wire_ == nullptr || !writeCommand(kPowerOnCommand)) return false;
  delay(10);
  if (!writeCommand(kContinuousHighResolutionCommand)) return false;
  delay(180);
  return true;
}

bool LightSensorBH1750::writeCommand(uint8_t command) {
  wire_->beginTransmission(address_);
  wire_->write(command);
  return wire_->endTransmission() == 0;
}

void LightSensorBH1750::markDisconnected() {
  ready_ = false;
  lastAttemptMs_ = millis();
}
