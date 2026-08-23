#import "../config.typ": *

= THIẾT KẾ KHỐI ĐO DÙNG BPW34

== Kiến trúc đo và yêu cầu đầu vào

Photodiode chỉ tạo dòng; một hệ đo công nghiệp còn cần quang học, mạch chuyển dòng–áp, lọc, ADC hoặc bộ so sánh và xử lý số. Mạch TIA giữ nút vào ở mức điện áp gần cố định, nhờ đó tuyến tính hơn cách mắc một điện trở tải lớn và giảm ảnh hưởng của điện dung lên điện áp nút cảm biến @hamamatsu_si_photodiodes @analog_cn0272.

#photo(
  "assets/hamamatsu_fig_3_1_tia.png",
  [Mạch TIA cơ bản với điện trở và điện dung hồi tiếp],
  width: 84%,
  source: [Trích từ Hamamatsu Photonics, Figure 3-1(a) @hamamatsu_si_photodiodes.],
  alt: "Photodiode và các phần tử ký sinh nối vào ngõ đảo op-amp; điện trở Rf và tụ Cf tạo nhánh hồi tiếp chuyển dòng quang thành điện áp.",
)

Hình trên trình bày trường hợp ngõ không đảo nối mốc $0 " V"$. Với nguồn đơn, mốc này được thay bằng điện áp tham chiếu $V_("ref")$ nằm trong miền common-mode của op-amp. Theo quy ước dòng quang đi vào nút tổng dòng, điện áp ra lý tưởng có dạng tổng quát

$ V_("out") = V_("ref") - I_("ph") R_f. $ <eq:tia-transfer>

Điện áp tham chiếu đặt điểm tối vào giữa miền làm việc của ADC; $R_f$ đặt độ lợi chuyển trở, còn $C_f$ khống chế băng thông nhiễu và hỗ trợ ổn định. Dòng bias, điện áp offset, giới hạn common-mode và khả năng kéo đầu ra của op-amp phải phù hợp nguồn cung cấp thực tế.

== Ví dụ chọn điện trở hồi tiếp

Ví dụ thiết kế một đầu thu tại $lambda = 950 " nm"$ với bức xạ cực đại đúng bằng điều kiện thử datasheet $E_("e,max") = 1 " mW/cm"^2$. Sử dụng nguồn đơn $5 " V"$, đặt $V_("ref") = 2.5 " V"$ và dành điện áp ra thấp nhất $V_("out,min") = 0.30 " V"$. Theo trị số dòng sáng điển hình $50 " µA"$:

$
  R_("f,max") = (V_("ref") - V_("out,min")) / I_("ph,max")
  = (2.5 - 0.30) / (50 " µA")
  = 44 " kΩ".
$ <eq:rf-max>

Chọn giá trị chuẩn $R_f = 39 " kΩ"$ cho biên chống bão hòa:

$
  V_("out,max-light") = 2.5 - 50 " µA" times 39 " kΩ"
  = 0.55 " V".
$ <eq:vout-max-light>

Nếu dùng dòng tối lớn nhất $I_("dark,max") = 30 " nA"$, sai lệch đầu ra chỉ do dòng tối ở $25 " °C"$ là

$
  abs(Delta V_("dark")) <= I_("dark,max") R_f
  = 30 " nA" times 39 " kΩ"
  = 1.17 " mV".
$ <eq:dark-offset>

Trị số $1.17 " mV"$ chưa gồm dòng bias và offset của op-amp, rò bề mặt PCB, ánh sáng nền hoặc trôi theo nhiệt độ. Vì vậy một mạch đo ánh sáng yếu cần đo mức tối khi khởi động, đặt guard ring quanh nút tổng dòng và giữ bề mặt PCB sạch.

== Giới hạn băng thông và kiểm tra nhiễu

Giả sử chọn $C_f = 22 " pF"$, cực do mạng hồi tiếp có tần số

$
  f_("p,f") = 1 / (2 pi R_f C_f)
  = 1 / (2 pi times 39 " kΩ" times 22 " pF")
  approx 185 " kHz".
$ <eq:feedback-pole>

Mức này phù hợp một cảm biến đếm hoặc đo biến thiên quang đến hàng chục kilohertz. Tuy nhiên, @eq:feedback-pole chỉ mô tả cực của mạng hồi tiếp. Dự trữ pha còn phụ thuộc $C_D$, điện dung ngõ vào op-amp, điện dung đường mạch và gain-bandwidth; giá trị $C_f$ cuối phải được kiểm tra bằng mô phỏng và xung thử với chính op-amp đã chọn.

Tại $T = 298 " K"$ và băng thông nhiễu $B = 10 " kHz"$, nhiễu nhiệt quy về dòng vào của $R_f = 39 " kΩ"$ là

$ i_("Rf,rms") = sqrt((4 k T B) / R_f) approx 65 " pA". $ <eq:rf-noise>

Ở mức sáng cực đại $I_("ph") = 50 " µA"$, shot noise xấp xỉ

$
  i_("shot,rms")
  = sqrt(2 q (50 " µA" + 30 " nA") times 10 " kHz")
  approx 0.40 " nA".
$ <eq:shot-example>

Hai thành phần này cho nhiễu đầu ra xấp xỉ $R_f sqrt(i_("Rf")^2 + i_("shot")^2) approx 15.8 " µV rms"$, chưa cộng nhiễu op-amp. Ở mức sáng thấp, nhiễu nhiệt, dòng bias và nhiễu môi trường có thể chi phối; ở mức sáng cao, shot noise tăng theo căn bậc hai của dòng quang.

#tbl(
  table(
    columns: (3.8cm, 3.6cm, 1fr),
    inset: (x: 5.5pt, y: 5pt),
    stroke: 0.45pt + rule-gray,
    fill: (_, y) => if y == 0 { pale-blue } else if calc.odd(y) { luma(250) },
    table.header(
      [#th[Nguồn sai số]], [#th[Dấu hiệu]], [#th[Biện pháp kỹ thuật]]
    ),
    [#td[Ánh sáng nền]],
    [#td[Offset thay đổi theo môi trường]],
    [#td[Ống che, bộ lọc quang khớp LED, điều chế nguồn sáng và giải điều chế đồng bộ.]],

    [#td[Dòng tối và rò PCB]],
    [#td[Trôi mức tối, tăng mạnh khi nóng]],
    [#td[Hiệu chuẩn tối; op-amp dòng bias thấp; guard ring; vệ sinh và phủ bảo vệ PCB.]],

    [#td[Bão hòa TIA]],
    [#td[Đầu ra dính rail, mất tuyến tính]],
    [#td[Tính $R_f$ theo dòng lớn nhất có dung sai; thêm nhiều thang đo hoặc hồi tiếp chuyển mạch.]],

    [#td[Dao động/peaking]],
    [#td[Ringing sau cạnh xung]],
    [#td[Chọn $C_f$ theo tổng điện dung và GBW; rút ngắn nút tổng dòng; kiểm tra dự trữ pha.]],

    [#td[Nhiễu điện từ]],
    [#td[Xung giả theo motor/relay]],
    [#td[Tách nguồn analog; che chắn; mass hợp lý; Schmitt trigger và thời gian xác nhận.]],
  ),
  [Các nguồn sai số thường gặp trong đầu đo photodiode công nghiệp],
)

== Xử lý ngưỡng sau TIA

Đoạn mã dưới đây minh họa cách đổi điện áp TIA thành dòng quang và dùng ngưỡng có hysteresis. Mã giả định ADC đã được hiệu chuẩn theo nguồn tham chiếu; photodiode không được nối trực tiếp vào chân ADC.

#figure(
  [
    ```cpp
    constexpr float V_REF = 2.500f;      // Điểm làm việc khi không có ánh sáng.
    constexpr float R_FEEDBACK = 39000.0f;
    constexpr float THRESHOLD_ON_UA = 8.0f;
    constexpr float THRESHOLD_OFF_UA = 6.0f;

    bool lightDetected = false;

    float photocurrentMicroamp(float vOut) {
      // Theo Vout = Vref - Iph*Rf; chặn giá trị âm do nhiễu/offset.
      const float currentA = (V_REF - vOut) / R_FEEDBACK;
      return max(0.0f, currentA * 1.0e6f);
    }

    void updateDetector(float vOut) {
      const float iPhoto = photocurrentMicroamp(vOut);

      if (!lightDetected && iPhoto >= THRESHOLD_ON_UA) {
        lightDetected = true;
      } else if (lightDetected && iPhoto <= THRESHOLD_OFF_UA) {
        lightDetected = false;
      }
    }
    ```
  ],
  kind: raw,
  supplement: [Mã nguồn],
  caption: [Chuyển đổi điện áp TIA sang dòng quang và phát hiện ngưỡng có hysteresis],
)

#callout(
  [Giới hạn của ví dụ],
  [
    $R_f = 39 " kΩ"$ được chọn theo dòng điển hình. Nếu sản phẩm phải bảo đảm với dung sai quang học và dòng sáng nhỏ nhất của linh kiện, ngưỡng phát hiện phải được xác lập từ phép đo mẫu, nhiệt độ và độ bẩn dự kiến. Thiết kế an toàn không lấy một giá trị datasheet điển hình làm ngưỡng duy nhất cho toàn bộ lô sản xuất.
  ],
  tone: "gray",
)
