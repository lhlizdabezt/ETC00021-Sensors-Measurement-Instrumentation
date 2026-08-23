#include "SoilMoistureMKE_S13.h"

SoilMoistureMKE_S13::SoilMoistureMKE_S13(uint8_t analogPin) {
  _pin = analogPin;
  _dryValue = 4095;   // Gia tri mac dinh khi kho hoan toan (can hieu chinh lai)
  _wetValue = 1500;   // Gia tri mac dinh khi uot hoan toan (can hieu chinh lai)
  _numSamples = 10;
}

void SoilMoistureMKE_S13::begin() {
  pinMode(_pin, INPUT);
#ifdef ARDUINO_ARCH_ESP32
  analogReadResolution(12); // ESP32: ADC 12-bit, gia tri 0-4095
  analogSetPinAttenuation(_pin, ADC_11db);
#endif
}

void SoilMoistureMKE_S13::setCalibration(int dryValue, int wetValue) {
  _dryValue = dryValue;
  _wetValue = wetValue;
}

void SoilMoistureMKE_S13::setSampleCount(uint8_t numSamples) {
  if (numSamples < 1) numSamples = 1;
  _numSamples = numSamples;
}

int SoilMoistureMKE_S13::readFiltered() {
  // Lay trung binh nhieu mau de giam nhieu tin hieu ADC
  long sum = 0;
  for (uint8_t i = 0; i < _numSamples; i++) {
    sum += analogRead(_pin);
    delay(5);
  }
  return (int)(sum / _numSamples);
}

int SoilMoistureMKE_S13::readRaw() {
  return readFiltered();
}

float SoilMoistureMKE_S13::readVoltage() {
  int raw = readFiltered();
  return (raw * 3.3f) / 4095.0f;
}

int SoilMoistureMKE_S13::readPercent() {
  int raw = readFiltered();
  // Cam bien dien dung: gia tri ADC GIAM khi do am TANG
  int percent = map(raw, _dryValue, _wetValue, 0, 100);
  if (percent < 0) percent = 0;
  if (percent > 100) percent = 100;
  return percent;
}

SoilMoistureLevel SoilMoistureMKE_S13::getMoistureLevel() {
  int percent = readPercent();
  if (percent < 30) return SOIL_DRY;
  else if (percent < 70) return SOIL_MOIST;
  else return SOIL_WET;
}
