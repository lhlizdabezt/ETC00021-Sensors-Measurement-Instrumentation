#pragma once

#include <Arduino.h>
#include <Wire.h>

// Trinh dieu khien toi gian cho OLED 1,3 inch SH1106 128x64.
// Khong phu thuoc Library Manager; chi dung Wire cua ESP32 Arduino core.
class AgriEyeOledSH1106 {
 public:
  static constexpr uint8_t WIDTH = 128;
  static constexpr uint8_t HEIGHT = 64;
  static constexpr uint8_t PAGE_COUNT = HEIGHT / 8;

  bool beginAuto(TwoWire& wire);
  bool begin(TwoWire& wire, uint8_t address);
  void clear();
  void clearPage(uint8_t page);
  void drawText(uint8_t x, uint8_t page, const char* text);
  bool flush();

  bool ready() const { return ready_; }
  uint8_t address() const { return address_; }

 private:
  bool probe(uint8_t address);
  bool sendCommand(uint8_t command);
  void drawChar(uint8_t x, uint8_t page, char character);

  TwoWire* wire_ = nullptr;
  uint8_t address_ = 0;
  bool ready_ = false;
  uint8_t frameBuffer_[WIDTH * PAGE_COUNT] = {};
};
