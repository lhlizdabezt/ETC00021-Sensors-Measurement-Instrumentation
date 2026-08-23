#import "../config.typ": *

= CƠ SỞ QUANG — ĐIỆN CỦA PHOTODIODE

Photodiode là linh kiện bán dẫn biến đổi công suất bức xạ tới thành dòng điện. BPW34 của Vishay được chọn làm linh kiện khảo sát. Mỗi trị số được đọc cùng điều kiện thử và nối với hệ quả thiết kế; phần ứng dụng vì vậy được đối chiếu theo miền phổ, tốc độ, điện dung, dòng tối và giới hạn điện của chính linh kiện này.

#callout([Phạm vi phân tích], [
  Phần datasheet sử dụng trị số do Vishay công bố tại $T_("amb") = 25 " °C"$ nếu bảng không ghi điều kiện khác. Các phép tính độ nhạy, hiệu suất lượng tử và mạch TIA là giá trị suy ra từ điều kiện thử điển hình; chúng không thay thế giới hạn bảo đảm trong datasheet. Ứng dụng công nghiệp được tách thành hai mức: ứng dụng phù hợp trực tiếp với BPW34 và ứng dụng cần loại photodiode chuyên dụng hơn.
])

== Cấu trúc PIN và cơ chế sinh dòng quang

BPW34 là photodiode PIN silicon. Giữa vùng P và N có một vùng bán dẫn gần như nội tại (I), làm vùng nghèo rộng hơn so với tiếp giáp PN thông thường. Khi photon có năng lượng lớn hơn hoặc bằng năng lượng vùng cấm $E_g$, photon bị hấp thụ và tạo một cặp electron–lỗ trống. Điện trường trong vùng nghèo tách hai hạt tải theo hai hướng, tạo ra dòng quang trong mạch ngoài @hamamatsu_si_photodiodes.

#photo(
  "assets/hamamatsu_fig_1_1_structure.png",
  [Mặt cắt photodiode silicon và vùng nghèo thu hạt tải quang sinh],
  width: 82%,
  source: [Trích từ Hamamatsu Photonics, Figure 1-1 @hamamatsu_si_photodiodes.],
  alt: "Mặt cắt photodiode silicon với lớp P, lớp N, vùng nghèo, hai điện cực và các hạt tải sinh ra bởi ánh sáng tới.",
)

Năng lượng của một photon tại bước sóng $lambda$ là

$ E_("ph") = h nu = (h c) / lambda . $ <eq:photon-energy>

Với silicon ở nhiệt độ phòng, $E_g approx 1.12 " eV"$, nên giới hạn bước sóng dài lý thuyết xấp xỉ

$ lambda_c = (h c) / E_g approx 1240 / 1.12 approx 1107 " nm". $ <eq:cutoff>

Giới hạn này giải thích vì sao photodiode silicon phù hợp vùng khả kiến và hồng ngoại gần nhưng không thu được các cửa sổ viễn thông $1310 " nm"$ và $1550 " nm"$. Ở hai bước sóng đó, detector InGaAs phù hợp hơn. Ở phía bước sóng ngắn, vật liệu cửa sổ và độ sâu tiếp giáp quyết định lượng ánh sáng đến được vùng hoạt động; vì vậy một linh kiện vỏ nhựa như BPW34 không nên được xem là detector UV chuyên dụng.

== Dòng quang, độ nhạy và hiệu suất lượng tử

Trong vùng tuyến tính, dòng quang tỷ lệ với công suất quang tới vùng nhạy:

$ I_("ph") = S_lambda P_("opt"), $ <eq:photocurrent>

trong đó $S_lambda$ là độ nhạy bức xạ tại bước sóng $lambda$, đơn vị $"A/W"$. Nếu $eta$ là hiệu suất lượng tử — tỷ số số hạt tải thu được trên số photon tới — thì

$
  S_lambda = (eta q lambda) / (h c),
  quad eta = (S_lambda h c) / (q lambda).
$ <eq:responsivity>

Khi $lambda$ tính bằng nanomet, dạng dùng nhanh là

$ eta approx (1240 S_lambda) / lambda_("nm"). $ <eq:qe-shortcut>

Quan hệ tuyến tính ở @eq:photocurrent là cơ sở để dùng photodiode trong phép đo cường độ, độ truyền qua, độ phản xạ và suy giảm quang. Tuy nhiên, phép đo theo lux chỉ đúng khi đáp ứng phổ của đầu đo đã được hiệu chỉnh gần với hàm thị giác $V(lambda)$; một photodiode silicon trần có độ nhạy hồng ngoại cao nên không tự động là lux meter chính xác.

== Mạch tương đương và hai chế độ phân cực

#photo(
  "assets/hamamatsu_fig_1_3_equivalent_circuit.png",
  [Mạch tương đương điện dùng để phân tích tín hiệu, nhiễu và băng thông của photodiode],
  width: 82%,
  source: [Trích từ Hamamatsu Photonics, Figure 1-3 @hamamatsu_si_photodiodes.],
  alt: "Mạch tương đương photodiode gồm nguồn dòng quang, diode, điện dung tiếp giáp, điện trở song song, điện trở nối tiếp và tải.",
)

Với chiều dòng diode thuận được chọn là dương, đặc tuyến chiếu sáng có thể viết ở dạng rút gọn

$ I_D = I_s (exp((q V_D) / (n k T)) - 1) - I_("ph"). $ <eq:iv>

Thành phần $I_("ph")$ dịch đặc tuyến dòng–áp xuống dưới. Khi ngắn mạch, $V_D approx 0$ và dòng ra gần bằng $I_("ph")$; khi hở mạch, dòng bằng không nhưng điện áp $V_("OC")$ phụ thuộc logarit vào mức sáng và nhạy với nhiệt độ. Vì mục tiêu đo lường cần quan hệ tuyến tính, dòng ngắn mạch hoặc dòng qua TIA thường hữu ích hơn điện áp hở mạch.

#tbl(
  table(
    columns: (2.5cm, 3.1cm, 4.2cm, 1fr),
    inset: (x: 5.5pt, y: 5pt),
    stroke: 0.45pt + rule-gray,
    fill: (_, y) => if y == 0 { pale-blue } else if calc.odd(y) { luma(250) },
    table.header(
      [#th[Chế độ]], [#th[Phân cực]], [#th[Ưu điểm chính]], [#th[Đổi lại]]
    ),
    [#td[Quang điện]],
    [#td[$V_R = 0$]],
    [#td[Tuyến tính tốt, dòng tối và nhiễu thấp; thích hợp đo quang chính xác.]],
    [#td[Điện dung tiếp giáp lớn hơn, đáp ứng chậm hơn.]],

    [#td[Quang dẫn]],
    [#td[Phân cực nghịch]],
    [#td[Vùng nghèo rộng hơn, điện dung giảm, tốc độ và giới hạn tuyến tính phía trên tăng.]],
    [#td[Dòng tối và shot noise tăng; phải giới hạn $V_R$ dưới định mức tuyệt đối.]],
  ),
  [So sánh hai chế độ vận hành phổ biến của photodiode],
)

== Nhiễu, NEP và băng thông

Giới hạn phát hiện ánh sáng yếu được quyết định bởi tổng nhiễu dòng. Hai thành phần cơ bản là shot noise do dòng quang/dòng tối và nhiễu nhiệt của điện trở song song hoặc điện trở hồi tiếp. Với băng thông nhiễu $B$:

$ i_("shot,rms") = sqrt(2 q (I_("ph") + I_("dark")) B), $ <eq:shot-noise>

$ i_("R,rms") = sqrt((4 k T B) / R). $ <eq:thermal-noise>

Các nguồn nhiễu độc lập được cộng theo căn tổng bình phương. Công suất nhiễu tương đương (NEP) quy đổi nhiễu dòng về công suất quang đầu vào:

$ "NEP" = i_n / S_lambda. $ <eq:nep>

NEP càng nhỏ thì detector càng có khả năng nhận tín hiệu yếu. Khi thiết kế mạch thật, còn phải cộng nhiễu dòng và nhiễu áp của op-amp, nhiễu nguồn, ánh sáng nền, nhiễu điện từ và sai số do dòng bias.

Điện dung tổng tại nút vào đặt ra một giới hạn tốc độ gần đúng:

$
  C_T = C_D + C_("in") + C_("stray"),
  quad f_("RC") approx 1 / (2 pi R_("eq") C_T).
$ <eq:rc-bandwidth>

Phân cực nghịch làm $C_D$ giảm nhưng làm $I_("dark")$ tăng. Đây là trao đổi trực tiếp giữa tốc độ và ngưỡng phát hiện. Với một xung có đáp ứng gần bậc nhất, quy tắc kiểm tra nhanh là $"BW" approx 0.35 / t_r$; thiết kế TIA chính xác vẫn phải kiểm tra gain-bandwidth, noise gain và dự trữ pha của op-amp @analog_cn0272.

#callout(
  [Kết luận của chương],
  [
    Photodiode không phải cảm biến điện áp lý tưởng mà là nguồn dòng rất nhỏ mắc cùng các phần tử ký sinh. Bốn tham số phải đọc đồng thời là độ nhạy theo bước sóng, dòng tối, điện dung tiếp giáp và thời gian đáp ứng. Chọn riêng một thông số lớn nhất không đủ để quyết định chất lượng hệ đo.
  ],
  tone: "amber",
)
