/*
  AgriEye - ESP32 NodeMCU-32S sensor node

  Cam bien:
  - MKE-S13 AO -> GPIO34 (ADC1)
  - MKE-S12 AO -> GPIO35 (ADC1)
  - BH1750 SDA -> GPIO21, SCL -> GPIO22
  - OLED SH1106 SDA -> GPIO21, SCK/SCL -> GPIO22
  NodeMCU tu doc, loc va hien thi cam bien cuc bo moi 500 ms.
  Khong dung Wi-Fi, HTTP hoac telemetry; website camera khong nhan cam bien.

  GPIO34/GPIO35 la ADC1 va chi co chuc nang ngo vao, phu hop hai ngo analog.
*/

#include <Arduino.h>
#include <Wire.h>

#include "AgriEyeOledSH1106.h"
#include "LightSensorBH1750.h"
#include "RainSensorMKE_S12.h"
#include "SoilMoistureMKE_S13.h"

constexpr char NODE_FIRMWARE_VERSION[] = "1.9.0-oled-only-custom-drivers";

constexpr int SOIL_PIN = 34;
constexpr int RAIN_PIN = 35;
constexpr int I2C_SDA_PIN = 21;
constexpr int I2C_SCL_PIN = 22;

// Bat buoc do lai tren dung cam bien.
// MKE-S13: de kho/ngoai khong khi -> SOIL_DRY_ADC;
// cam vao dat uot -> SOIL_WET_ADC.
constexpr int SOIL_DRY_ADC = 4095;
constexpr int SOIL_WET_ADC = 1500;

// MKE-S12: dau do kho -> RAIN_DRY_ADC;
// nho nuoc phu be mat -> RAIN_WET_ADC.
constexpr int RAIN_DRY_ADC = 4095;
constexpr int RAIN_WET_ADC = 1500;

constexpr uint8_t ANALOG_SAMPLE_COUNT = 12;
// Chu ky 500 ms: hai kenh ADC (12 mau/kenh) va mot lan flush SH1106
// van hoan tat du kha xa truoc moc tiep theo, khong can delay chan 500 ms.
constexpr uint32_t DISPLAY_INTERVAL_MS = 500;
constexpr uint32_t BH1750_RETRY_INTERVAL_MS = 10000;
constexpr uint32_t OLED_RETRY_INTERVAL_MS = 10000;

SoilMoistureMKE_S13 soilSensor(SOIL_PIN);
RainSensorMKE_S12 rainSensor(RAIN_PIN);
LightSensorBH1750 lightSensor;
AgriEyeOledSH1106 oled;
uint32_t lastDisplayMs = 0;
uint32_t lastOledRetryMs = 0;
bool oledReady = false;

bool ensureOled() {
  if (oledReady && oled.ready()) return true;

  const uint32_t now = millis();
  if (lastOledRetryMs != 0 &&
      now - lastOledRetryMs < OLED_RETRY_INTERVAL_MS) {
    return false;
  }

  lastOledRetryMs = now;
  oledReady = oled.beginAuto(Wire);
  if (oledReady) {
    Serial.printf("[OLED] SH1106 san sang tai 0x%02X.\n", oled.address());
  } else {
    Serial.println("[OLED] Chua phat hien; node van tiep tuc hoat dong.");
  }
  return oledReady;
}

void showOledStartup() {
  if (!oledReady) return;
  oled.clear();
  oled.drawText(11, 0, "DO AN CAM BIEN DO");
  oled.drawText(20, 2, "AGRIEYE");
  oled.drawText(13, 4, "3 CAM BIEN + OLED");
  oled.drawText(29, 6, "FW 1.9.0");
  if (!oled.flush()) {
    oledReady = false;
    lastOledRetryMs = millis();
  }
}

void showOledMeasurements(
  int soilPercent,
  int rainPercent,
  float lux
) {
  if (!ensureOled()) return;

  char line[22];
  oled.clear();
  oled.drawText(11, 0, "DO AN CAM BIEN DO");
  oled.drawText(38, 1, "AGRIEYE");

  snprintf(line, sizeof(line), "DAT:  %3d%%", soilPercent);
  oled.drawText(0, 2, line);

  snprintf(line, sizeof(line), "MUA:  %3d%%", rainPercent);
  oled.drawText(0, 3, line);

  if (isnan(lux)) {
    snprintf(line, sizeof(line), "SANG --- LX");
  } else if (lux > 99999.0f) {
    snprintf(line, sizeof(line), "SANG >99999 LX");
  } else {
    snprintf(line, sizeof(line), "SANG %.1F LX", lux);
  }
  oled.drawText(0, 4, line);

  snprintf(line, sizeof(line), "BH1750: %s", lightSensor.ready() ? "OK" : "WAIT");
  oled.drawText(0, 6, line);

  if (!oled.flush()) {
    oledReady = false;
    lastOledRetryMs = millis();
    Serial.println("[OLED] Mat ket noi I2C; se tu thu lai.");
  }
}

void setup() {
  Serial.begin(115200);
  delay(600);
  Serial.println();
  Serial.println("========================================");
  Serial.println(" AgriEye NodeMCU-32S - Sensor node");
  Serial.println("========================================");
  Serial.printf("[SYS] Firmware: %s\n", NODE_FIRMWARE_VERSION);

  soilSensor.begin();
  soilSensor.setCalibration(SOIL_DRY_ADC, SOIL_WET_ADC);
  soilSensor.setSampleCount(ANALOG_SAMPLE_COUNT);

  rainSensor.begin();
  if (!rainSensor.setCalibration(RAIN_DRY_ADC, RAIN_WET_ADC)) {
    Serial.println("[MKE-S12] Hieu chinh khong hop le; dung gia tri mac dinh.");
  }
  rainSensor.setSampleCount(ANALOG_SAMPLE_COUNT);

  Wire.begin(I2C_SDA_PIN, I2C_SCL_PIN);

  oledReady = oled.beginAuto(Wire);
  lastOledRetryMs = millis();
  if (oledReady) {
    Serial.printf("[OLED] SH1106 san sang tai 0x%02X.\n", oled.address());
    showOledStartup();
  } else {
    Serial.println(
      "[OLED] Khong phat hien 0x3C/0x3D; node van chay va se thu lai."
    );
  }

  if (lightSensor.begin(Wire, BH1750_RETRY_INTERVAL_MS)) {
    Serial.printf("[BH1750] Driver tu viet san sang tai 0x%02X.\n",
                  lightSensor.address());
  } else {
    Serial.println(
      "[BH1750] Khong phat hien tai 0x23; se thu lai moi 10 giay."
    );
  }

}

void loop() {
  const uint32_t now = millis();
  if (now - lastDisplayMs >= DISPLAY_INTERVAL_MS) {
    lastDisplayMs = now;

    const int soilPercent = soilSensor.readPercent();
    const RainSensorReading rain = rainSensor.read();
    float lux = NAN;
    const bool lightWasReady = lightSensor.ready();
    const bool lightValid = lightSensor.readLux(lux);
    if (lightWasReady && !lightValid) {
      Serial.println("[BH1750] Mat du lieu I2C; se tu thu lai.");
    } else if (!lightWasReady && lightValid) {
      Serial.println("[BH1750] Da ket noi lai cam bien.");
    }

    showOledMeasurements(
      soilPercent,
      rain.wetnessPercent,
      lux
    );
  }

  delay(10);
}
