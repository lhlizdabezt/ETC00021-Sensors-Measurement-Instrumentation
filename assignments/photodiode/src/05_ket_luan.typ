#import "../config.typ": *

= KẾT LUẬN KỸ THUẬT

BPW34 là photodiode PIN silicon có diện tích nhạy $7.5 " mm"^2$, dải phổ mức 10% từ $430$ đến $1100 " nm"$, cực đại gần $900 " nm"$, góc nửa độ nhạy $plus.minus 65 degree$ và thời gian lên/xuống điển hình $100 " ns"$ trong điều kiện thử quy định. Từ dòng sáng ngược điển hình tại $950 " nm"$, độ nhạy suy ra xấp xỉ $0.67 " A/W"$ và hiệu suất lượng tử xấp xỉ $87%$. Các trị số suy ra này dùng để hiểu linh kiện; thiết kế bảo đảm phải quay lại các giới hạn min/max của datasheet.

Mạch TIA là giao diện phù hợp để chuyển dòng quang thành điện áp. Ví dụ nguồn đơn $5 " V"$, $V_("ref") = 2.5 " V"$, $R_f = 39 " kΩ"$ cho điện áp khoảng $0.55 " V"$ tại dòng sáng điển hình $50 " µA"$ và sai lệch do dòng tối lớn nhất khoảng $1.17 " mV"$ ở $25 " °C"$. $C_f$ không được chọn chỉ từ một công thức RC; phải kiểm tra cùng điện dung diode, op-amp và ký sinh PCB.

#tbl(
  table(
    columns: (3.25cm, 4.55cm, 1fr),
    inset: (x: 5.5pt, y: 5.2pt),
    stroke: 0.45pt + rule-gray,
    fill: (_, y) => if y == 0 { pale-blue } else if calc.odd(y) { luma(250) },
    table.header(
      [#th[Tiêu chí]], [#th[Dữ liệu quyết định]], [#th[Hệ quả đối với hệ đo]]
    ),
    [#td[Miền phổ]],
    [#td[$430$–$1100 " nm"$, cực đại gần $900 " nm"$.]],
    [#td[Chọn nguồn khả kiến/NIR; không dùng cho cửa sổ sợi quang $1310/1550 " nm"$.]],

    [#td[Dải dòng]],
    [#td[$I_("ra,min") = 40 " µA"$, $I_("ra,typ") = 50 " µA"$ tại điều kiện thử; $I_("dark,max") = 30 " nA"$.]],
    [#td[Chọn $R_f$ theo cả mức sáng nhỏ nhất, lớn nhất và sai lệch tối; chừa biên ADC.]],

    [#td[Tốc độ và ổn định]],
    [#td[$C_D = 70 " pF"$ tại $0 " V"$, điển hình $25 " pF"$ tại $3 " V"$; $t_r = t_f = 100 " ns"$ trong tải chuẩn.]],
    [#td[Phân cực nghịch khi cần tốc độ; kiểm tra lại TIA, $C_f$, GBW và dự trữ pha.]],

    [#td[Quang–cơ]],
    [#td[Diện tích nhạy $7.5 " mm"^2$, góc nửa độ nhạy $plus.minus 65 degree$.]],
    [#td[Dễ căn chỉnh nhưng nhận nhiều ánh sáng nền; cần khẩu độ, ống che và lọc quang.]],

    [#td[Môi trường]],
    [#td[Dải làm việc $-40$ đến $+100 " °C"$; $60 " V"$ và $215 " mW"$ là giới hạn tuyệt đối.]],
    [#td[Hiệu chuẩn tối theo nhiệt độ; không vận hành sát giới hạn; bảo vệ ESD và rò PCB.]],
  ),
  [Các kiểm tra cần hoàn tất trước khi đưa BPW34 vào hệ đo @vishay_bpw34_datasheet],
)

Trong tự động hóa, BPW34 phù hợp nhất với cảm biến thu–phát dùng LED hồng ngoại, đầu thu phản xạ, encoder đơn giản, đầu báo tán xạ và liên kết quang NIR cự ly ngắn. Độ tin cậy hệ thống không chỉ phụ thuộc photodiode: quang học quyết định lượng sáng và trường nhìn; TIA quyết định độ lợi, nhiễu và băng thông; cơ khí quyết định căn chỉnh và chống bụi; hiệu chuẩn quyết định ngưỡng theo nhiệt độ và lão hóa.

#result-box([Kết luận chọn linh kiện], [
  Chọn BPW34 khi cần detector silicon diện tích tương đối lớn, nhạy khả kiến–hồng ngoại gần, tốc độ mức vừa và dễ lắp thử. Không chọn chỉ vì “độ nhạy cao”; trước khi chốt thiết kế phải kiểm tra đồng thời bước sóng nguồn, dòng sáng nhỏ nhất, dòng tối lớn nhất, điện dung tại điện áp làm việc, băng thông TIA, trường nhìn và điều kiện môi trường.
])
