#pragma once

// Anh xa output index cua model sang mo ta de nguoi dung doc duoc.
// Thu tu bat buoc trung khop 1:1 voi kAgriEyeLabels va output tensor 38 lop.
struct AgriEyeClassInfoVi {
  const char *plant;
  const char *condition;
  bool healthy;
};

static const AgriEyeClassInfoVi kAgriEyeClassInfoVi[38] = {
  {"Táo", "Bệnh ghẻ táo", false},
  {"Táo", "Bệnh thối đen", false},
  {"Táo", "Bệnh gỉ sắt tuyết tùng - táo", false},
  {"Táo", "Khỏe mạnh", true},
  {"Việt quất", "Khỏe mạnh", true},
  {"Anh đào (kể cả anh đào chua)", "Bệnh phấn trắng", false},
  {"Anh đào (kể cả anh đào chua)", "Khỏe mạnh", true},
  {"Ngô (bắp)", "Bệnh đốm lá xám Cercospora", false},
  {"Ngô (bắp)", "Bệnh gỉ sắt thường", false},
  {"Ngô (bắp)", "Bệnh cháy lá phương Bắc", false},
  {"Ngô (bắp)", "Khỏe mạnh", true},
  {"Nho", "Bệnh thối đen", false},
  {"Nho", "Bệnh Esca (sởi đen)", false},
  {"Nho", "Bệnh cháy lá (đốm lá Isariopsis)", false},
  {"Nho", "Khỏe mạnh", true},
  {"Cam", "Bệnh vàng lá gân xanh (Huanglongbing)", false},
  {"Đào", "Bệnh đốm vi khuẩn", false},
  {"Đào", "Khỏe mạnh", true},
  {"Ớt chuông", "Bệnh đốm vi khuẩn", false},
  {"Ớt chuông", "Khỏe mạnh", true},
  {"Khoai tây", "Bệnh cháy lá sớm", false},
  {"Khoai tây", "Bệnh mốc sương (cháy lá muộn)", false},
  {"Khoai tây", "Khỏe mạnh", true},
  {"Mâm xôi", "Khỏe mạnh", true},
  {"Đậu nành", "Khỏe mạnh", true},
  {"Bí", "Bệnh phấn trắng", false},
  {"Dâu tây", "Bệnh cháy lá", false},
  {"Dâu tây", "Khỏe mạnh", true},
  {"Cà chua", "Bệnh đốm vi khuẩn", false},
  {"Cà chua", "Bệnh cháy lá sớm", false},
  {"Cà chua", "Bệnh mốc sương (cháy lá muộn)", false},
  {"Cà chua", "Bệnh mốc lá", false},
  {"Cà chua", "Bệnh đốm lá Septoria", false},
  {"Cà chua", "Nhện đỏ hai chấm", false},
  {"Cà chua", "Bệnh đốm vòng (Target spot)", false},
  {"Cà chua", "Virus xoăn vàng lá cà chua", false},
  {"Cà chua", "Virus khảm cà chua", false},
  {"Cà chua", "Khỏe mạnh", true}
};

static_assert(
  sizeof(kAgriEyeClassInfoVi) / sizeof(kAgriEyeClassInfoVi[0]) == 38,
  "Bang tieng Viet phai co dung 38 lop."
);
