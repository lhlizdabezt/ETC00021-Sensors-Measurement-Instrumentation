#ifndef SoilMoistureMKE_S13_h
#define SoilMoistureMKE_S13_h

#include <Arduino.h>

// Muc do am dat
enum SoilMoistureLevel {
  SOIL_DRY,    // Kho
  SOIL_MOIST,  // Am vua
  SOIL_WET     // Uot
};

class SoilMoistureMKE_S13 {
  public:
    SoilMoistureMKE_S13(uint8_t analogPin);

    void begin();

    // Hieu chinh cam bien theo thuc te:
    // dryValue = gia tri analogRead() khi cam bien de trong khong khi (kho hoan toan)
    // wetValue = gia tri analogRead() khi cam bien ngap hoan toan trong nuoc
    void setCalibration(int dryValue, int wetValue);

    // So mau lay trung binh de loc nhieu (mac dinh = 10)
    void setSampleCount(uint8_t numSamples);

    int   readRaw();       // Gia tri ADC tho (da loc nhieu)
    float readVoltage();   // Quy doi ra dien ap (V), tham chieu 3.3V, 12-bit
    int   readPercent();   // Phan tram do am dat (0-100%)

    SoilMoistureLevel getMoistureLevel();

  private:
    uint8_t _pin;
    int _dryValue;
    int _wetValue;
    uint8_t _numSamples;

    int readFiltered();
};

#endif
