#import "../config.typ": *

#pagebreak()
#unnumbered-chapter([PHỤ LỤC — TRÍCH ĐOẠN MÃ NGUỒN TIÊU BIỂU])

Phụ lục chỉ in các hợp đồng `.h` và phần hiện thực `.cpp` trực tiếp chứng minh quyết định kỹ thuật. Mỗi đoạn giữ phạm vi dòng để đối chiếu; phần giải thích đã đặt ở chương chính.

#code-excerpt(
  "code/AgriEye_NodeMCU_Sensors.ino",
  [A. NodeMCU-32S — lịch đo và cập nhật OLED 500 ms],
  168,
  192,
)

#pagebreak()
#code-excerpt(
  "code/RainSensorMKE_S12.h",
  [B. Nguyễn Tuấn Kiệt — hợp đồng thư viện MKE-S12],
  1,
  30,
)

#pagebreak()
#code-excerpt(
  "code/RainSensorMKE_S12.cpp",
  [C. Nguyễn Tuấn Kiệt — lọc và hiệu chuẩn MKE-S12],
  39,
  68,
)

#pagebreak()
#code-excerpt(
  "code/SoilMoistureMKE_S13.h",
  [D. Trần Tấn Đạt — hợp đồng thư viện MKE-S13],
  1,
  30,
)

#pagebreak()
#code-excerpt(
  "code/SoilMoistureMKE_S13.cpp",
  [E. Trần Tấn Đạt — lấy mẫu và quy đổi MKE-S13],
  1,
  30,
)

#pagebreak()
#code-excerpt(
  "code/LightSensorBH1750.h",
  [F. BH1750 — hợp đồng thư viện I²C tự tổ chức],
  1,
  27,
)

#pagebreak()
#code-excerpt(
  "code/LightSensorBH1750.cpp",
  [G. BH1750 — giao dịch I²C và quy đổi độ rọi],
  18,
  47,
)

#pagebreak()
#code-excerpt(
  "code/AgriEye_ESP32CAM_Portable.ino",
  [H. Lương Hải Long — phân loại, margin và nhánh unknown],
  969,
  998,
)

#pagebreak()
#code-excerpt(
  "code/AgriEyeSdLogger.h",
  [I. Logger microSD — hợp đồng JPEG, metadata và quota],
  1,
  30,
)

#pagebreak()
#code-excerpt(
  "code/AgriEyeSdLogger.cpp",
  [J. Logger microSD — mount fail-open và record truy vết],
  1,
  30,
)
