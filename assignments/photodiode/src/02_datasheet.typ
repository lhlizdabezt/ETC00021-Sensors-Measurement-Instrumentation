#import "../config.typ": *

= PHÂN TÍCH DATASHEET VISHAY BPW34

== Nhận dạng linh kiện và phạm vi sử dụng

BPW34 là silicon PIN photodiode dạng xuyên lỗ, cửa sổ nhìn từ trên, diện tích nhạy $7.5 " mm"^2$. Vishay mô tả linh kiện cho detector quang tốc độ cao, nhạy với ánh sáng khả kiến và hồng ngoại gần. Kích thước thân danh định là $5.4 times 4.3 times 3.2 " mm"$, góc nửa độ nhạy $plus.minus 65 degree$ @vishay_bpw34_datasheet @vishay_bpw34_product.

#photo(
  "assets/bpw34_product.jpg",
  [Hình dạng vỏ xuyên lỗ, nhìn từ trên của BPW34],
  width: 31%,
  source: [Nguồn ảnh: Vishay Intertechnology @vishay_bpw34_product.],
  alt: "Hình minh họa vỏ nhựa phẳng của BPW34 với hai chân xuyên lỗ.",
)

Vỏ trong suốt cho phép thu cả khả kiến lẫn hồng ngoại gần. Diện tích nhạy lớn giúp thu nhiều công suất hơn khi chùm sáng khó hội tụ chính xác, nhưng đồng thời làm điện dung lớn hơn so với detector diện tích nhỏ. Vì vậy BPW34 phù hợp tốt cho cảm biến hiện diện, encoder tốc độ vừa, đo cường độ và thu quang cự ly ngắn; nó không phải lựa chọn tối ưu cho đường truyền quang hàng trăm megahertz.

== Giới hạn tuyệt đối

#tbl(
  table(
    columns: (4.4cm, 5.0cm, 2.3cm, 1fr),
    inset: (x: 5pt, y: 4.7pt),
    stroke: 0.45pt + rule-gray,
    fill: (_, y) => if y == 0 { pale-blue } else if calc.odd(y) { luma(250) },
    table.header(
      [#th[Đại lượng]], [#th[Điều kiện]], [#th[Ký hiệu]], [#th[Giới hạn]]
    ),
    [#td[Điện áp ngược]],
    [#td[$T_("amb") = 25 " °C"$]],
    [#td[$V_R$]],
    [#td(align-value: center)[$60 " V"$]],

    [#td[Công suất tiêu tán]],
    [#td[$T_("amb") <= 25 " °C"$]],
    [#td[$P_V$]],
    [#td(align-value: center)[$215 " mW"$]],

    [#td[Nhiệt độ tiếp giáp]],
    [#td[—]],
    [#td[$T_j$]],
    [#td(align-value: center)[$100 " °C"$]],

    [#td[Dải nhiệt độ làm việc]],
    [#td[—]],
    [#td[$T_("amb")$]],
    [#td(align-value: center)[$-40 … +100 " °C"$]],

    [#td[Dải nhiệt độ lưu trữ]],
    [#td[—]],
    [#td[$T_("stg")$]],
    [#td(align-value: center)[$-40 … +100 " °C"$]],

    [#td[Nhiệt trở tiếp giáp–môi trường]],
    [#td[Dây Cu $0.14 " mm"^2$]],
    [#td[$R_("thJA")$]],
    [#td(align-value: center)[$350 " K/W"$]],

    [#td[Nhiệt độ hàn]],
    [#td[$t <= 3 " s"$]],
    [#td[$T_("sd")$]],
    [#td(align-value: center)[$260 " °C"$]],
  ),
  [Các giới hạn tuyệt đối của BPW34 tại nhiệt độ môi trường 25 °C @vishay_bpw34_datasheet],
)

#callout(
  [Cách đọc đúng],
  [
    “Giới hạn tuyệt đối” là ranh giới không được vượt qua, không phải điểm vận hành khuyến nghị. Chẳng hạn, $V_R = 60 " V"$ là giới hạn điện áp ngược; mạch đo thông thường chỉ cần vài volt để giảm điện dung. Thiết kế còn phải chừa biên cho quá áp nguồn, xung ESD, nhiệt độ và dung sai linh kiện.
  ],
  tone: "amber",
)

== Đặc tính quang — điện chính

#let spec-label(body) = [
  #set par(first-line-indent: 0pt, justify: false, leading: 0.76em)
  #align(left)[#body]
]

#tbl(
  table(
    columns: (3.0cm, 7.6cm, 1.35cm, 1.5cm, 1.35cm, 1.2cm),
    inset: (x: 4.2pt, y: 4.4pt),
    stroke: 0.42pt + rule-gray,
    fill: (_, y) => if y == 0 { pale-blue } else if calc.odd(y) { luma(250) },
    table.header(
      [#th[Thông số]],
      [#th[Điều kiện thử]],
      [#th[Nhỏ nhất]],
      [#th[Điển hình]],
      [#th[Lớn nhất]],
      [#th[Đơn vị]],
    ),
    [#spec-label[Điện áp đánh thủng]],
    [#td[$I_R = 100 " µA", E = 0$]],
    [#td(align-value: center)[60]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[V]],

    [#spec-label[Dòng tối ngược]],
    [#td[$V_R = 10 " V", E = 0$]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[2]],
    [#td(align-value: center)[30]],
    [#td(align-value: center)[nA]],

    [#spec-label[Điện dung diode]],
    [#td[$V_R = 0, f = 1 " MHz"$]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[70]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[pF]],

    [#spec-label[Điện dung diode]],
    [#td[$V_R = 3 " V", f = 1 " MHz"$]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[25]],
    [#td(align-value: center)[40]],
    [#td(align-value: center)[pF]],

    [#spec-label[Điện áp hở mạch]],
    [#td[$E_e = 1 " mW/cm"^2, lambda = 950 " nm"$]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[350]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[mV]],

    [#spec-label[Dòng ngắn mạch]],
    [#td[$E_e = 1 " mW/cm"^2, lambda = 950 " nm"$]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[47]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[µA]],

    [#spec-label[Dòng sáng ngược]],
    [#td[$E_e = 1 " mW/cm"^2, lambda = 950 " nm", V_R = 5 " V"$]],
    [#td(align-value: center)[40]],
    [#td(align-value: center)[50]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[µA]],

    [#spec-label[Bước sóng nhạy cực đại]],
    [#td[—]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[900]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[nm]],

    [#spec-label[Dải phổ tại mức 10%]],
    [#td[—]],
    [#td(align-value: center)[430]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[1100]],
    [#td(align-value: center)[nm]],

    [#spec-label[NEP]],
    [#td[$V_R = 10 " V", lambda = 950 " nm"$]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[$4 times 10^(-14)$]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[$"W"/sqrt("Hz")$]],

    [#spec-label[Thời gian lên / xuống]],
    [#td[$V_R = 10 " V", R_L = 1 " kΩ", lambda = 820 " nm"$]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[100 / 100]],
    [#td(align-value: center)[—]],
    [#td(align-value: center)[ns]],
  ),
  [Các đặc tính cơ bản của BPW34 tại 25 °C @vishay_bpw34_datasheet],
)

Ba nhận xét thiết kế rút ra trực tiếp từ bảng. Thứ nhất, dòng tối có độ phân tán lớn: $2 " nA"$ là trị số điển hình nhưng $30 " nA"$ mới là giới hạn cần dùng khi tính sai số xấu nhất. Thứ hai, phân cực ngược $3 " V"$ làm điện dung điển hình giảm từ $70 " pF"$ xuống $25 " pF"$, tức giảm khoảng $64.3%$; đổi lại hệ đo phải xử lý dòng tối và nhiễu tăng. Thứ ba, thời gian $100 " ns"$ chỉ đúng tại $V_R = 10 " V"$, $R_L = 1 " kΩ"$ và $lambda = 820 " nm"$; không thể lấy con số này cho một mạch TIA có hồi tiếp hàng trăm kilohm.

== Các đường đặc tính và ý nghĩa

#photo(
  "assets/bpw34_characteristic_curves.png",
  [Các đường đặc tính dòng sáng, điện dung, đáp ứng phổ và đáp ứng góc của BPW34],
  width: 82%,
  source: [Trích trang 3 datasheet BPW34, Vishay Semiconductors @vishay_bpw34_datasheet.],
  alt: "Sáu đồ thị datasheet: dòng sáng theo bức xạ, độ rọi và điện áp ngược; điện dung theo điện áp; độ nhạy phổ theo bước sóng; độ nhạy theo góc.",
)

Đồ thị dòng sáng theo bức xạ và theo độ rọi gần đường thẳng trên thang logarit, xác nhận miền tuyến tính rộng. Đồ thị $C_D(V_R)$ cho thấy lợi ích tốc độ lớn nhất xuất hiện ở vài volt phân cực đầu; tăng điện áp tiếp tục cho mức giảm điện dung nhỏ dần. Đường phổ đạt cực đại gần $900 " nm"$ và giảm nhanh sau $950 " nm"$; đường đáp ứng góc rộng đến $plus.minus 65 degree$ giúp lắp đặt dễ hơn nhưng cũng làm detector nhận nhiều ánh sáng nền hơn. Trong cảm biến công nghiệp, ống che sáng, thấu kính và bộ lọc quang thường cần thiết để thu hẹp trường nhìn.

Nếu quy đổi thời gian lên $t_r = 100 " ns"$ theo mô hình một cực, băng thông tương đương là

$
  "BW"_("10–90") approx 0.35 / t_r = 0.35 / (100 " ns") approx 3.5 " MHz".
$ <eq:bpw34-bandwidth>

Kết quả này chỉ là phép kiểm tra nhanh theo điều kiện tải datasheet, không phải băng thông bảo đảm của mọi mạch ứng dụng.

== Suy ra độ nhạy bức xạ tại 950 nm

Datasheet cho $E_e = 1 " mW/cm"^2$, diện tích nhạy $A = 7.5 " mm"^2 = 0.075 " cm"^2$ và dòng sáng ngược điển hình $I_("ra") = 50 " µA"$. Công suất quang đi vào toàn bộ vùng nhạy là

$
  P_("opt") = E_e A
  = 1 " mW/cm"^2 times 0.075 " cm"^2
  = 75 " µW".
$ <eq:bpw34-power>

Độ nhạy suy ra tại $950 " nm"$:

$
  S_(950) approx I_("ra") / P_("opt")
  = (50 " µA") / (75 " µW")
  approx 0.667 " A/W".
$ <eq:bpw34-responsivity>

Hiệu suất lượng tử tương ứng:

$
  eta_(950) approx (1240 times 0.667) / 950 approx 0.870 approx 87.0%.
$ <eq:bpw34-qe>

#result-box([Kết quả suy ra từ điều kiện thử điển hình], [
  Tại $lambda = 950 " nm"$, nếu bức xạ phủ đều toàn bộ diện tích nhạy, BPW34 có độ nhạy điển hình suy ra khoảng $0.67 " A/W"$ và hiệu suất lượng tử khoảng $87%$. Hai con số này là phép suy ra từ $I_("ra") = 50 " µA"$, không phải giới hạn min/max do hãng bảo đảm. Khi tính thiết kế sản xuất, phải dùng dòng sáng nhỏ nhất $40 " µA"$ cùng dung sai của nguồn sáng và quang học.
])

#pagebreak(weak: true)

== Đánh giá kỹ thuật linh kiện

#tbl(
  table(
    columns: (3.3cm, 1fr, 1fr),
    inset: (x: 5.5pt, y: 5pt),
    stroke: 0.45pt + rule-gray,
    fill: (_, y) => if y == 0 { pale-blue } else if calc.odd(y) { luma(250) },
    table.header([#th[Tiêu chí]], [#th[Điểm mạnh]], [#th[Giới hạn cần xử lý]]),
    [#td[Thu quang]],
    [#td[Diện tích $7.5 " mm"^2$, góc thu rộng, nhạy khả kiến–NIR.]],
    [#td[Dễ nhận ánh sáng môi trường; cần che sáng và lọc phổ.]],

    [#td[Tốc độ]],
    [#td[$t_r = t_f = 100 " ns"$ trong điều kiện chuẩn; $C_D$ giảm khi phân cực nghịch.]],
    [#td[Diện tích lớn làm điện dung cao; tốc độ phụ thuộc mạnh vào tải và TIA.]],

    [#td[Đo ánh sáng yếu]],
    [#td[Dòng tối điển hình thấp, NEP công bố ở $950 " nm"$.]],
    [#td[Phải tính theo $I_("dark,max") = 30 " nA"$; nhiệt độ và rò PCB có thể chi phối.]],

    [#td[Tích hợp cơ khí]],
    [#td[Vỏ xuyên lỗ đơn giản, dễ thử nghiệm và căn chỉnh.]],
    [#td[Không có đầu nối quang, không phải SMD, không đạt chuẩn cảm biến công nghiệp hoàn chỉnh.]],
  ),
  [Đánh giá BPW34 từ góc nhìn thiết kế hệ đo],
)
