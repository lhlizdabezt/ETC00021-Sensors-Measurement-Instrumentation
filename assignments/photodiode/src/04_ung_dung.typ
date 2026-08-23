#import "../config.typ": *

= ỨNG DỤNG PHOTODIODE TRONG CÔNG NGHIỆP

== Bản đồ ứng dụng và tiêu chí chọn detector

Photodiode xuất hiện ở nơi cần biến đổi một đường truyền quang thành tín hiệu điện có thể định lượng. Cùng một nguyên lý nhưng hình học quang, bước sóng, băng thông và thuật toán xử lý khác nhau đáng kể. Tài liệu Hamamatsu nêu các nhóm ứng dụng điển hình gồm máy phân tích kích thước hạt, đầu đọc mã vạch, cảm biến UV, encoder quay và cảm biến màu @hamamatsu_si_photodiodes. Bảng dưới bổ sung đánh giá riêng đối với BPW34.

#tbl(
  table(
    columns: (3.0cm, 3.6cm, 3.3cm, 1fr),
    inset: (x: 4.7pt, y: 4.8pt),
    stroke: 0.43pt + rule-gray,
    fill: (_, y) => if y == 0 { pale-blue } else if calc.odd(y) { luma(250) },
    table.header(
      [#th[Ứng dụng]],
      [#th[Cấu hình quang]],
      [#th[Tín hiệu cần lấy]],
      [#th[Mức phù hợp của BPW34]],
    ),
    [#td[Cảm biến quang băng tải]],
    [#td[LED IR thu–phát độc lập hoặc phản xạ gương]],
    [#td[Hai mức sáng/tối; cạnh xung]],
    [#td[Cao: phổ 850–950 nm phù hợp, diện tích lớn dễ căn chỉnh.]],

    [#td[Encoder quay]],
    [#td[LED, đĩa khe, photodiode đơn hoặc mảng]],
    [#td[Xung A/B/Z; tần số tỷ lệ tốc độ]],
    [#td[Trung bình–cao cho encoder đơn giản; loại nhiều phần tử tốt hơn khi cần quadrature chính xác.]],

    [#td[Đọc mã và kiểm tra màu]],
    [#td[Chiếu phản xạ, thấu kính, bộ lọc/mảng RGB]],
    [#td[Biên độ phản xạ theo vị trí hoặc màu]],
    [#td[Có điều kiện: BPW34 cần bộ lọc và cơ cấu quét; không tự phân tách màu.]],

    [#td[Phân tích hạt / khói]],
    [#td[Laser/LED và thu ánh sáng tán xạ]],
    [#td[Dòng rất nhỏ theo góc hoặc mật độ hạt]],
    [#td[Phù hợp cho kênh đơn NIR; máy phân tích hạt chính xác thường dùng mảng detector.]],

    [#td[Thu quang và giám sát công suất]],
    [#td[Sợi quang hoặc ghép tự do vào PIN photodiode]],
    [#td[Dữ liệu AC hoặc mức công suất]],
    [#td[Chỉ phù hợp khả kiến/NIR và tốc độ vừa; không thu 1310/1550 nm.]],

    [#td[UV / giám sát ngọn lửa]],
    [#td[Bộ lọc phổ và detector UV chuyên dụng]],
    [#td[Bức xạ UV/IR đặc trưng, nhấp nháy]],
    [#td[Thấp cho UV vì BPW34 bắt đầu khoảng 430 nm; nên dùng UV-enhanced Si, SiC hoặc detector theo phổ yêu cầu.]],
  ),
  [Đối chiếu các ứng dụng công nghiệp với đặc tính của BPW34],
)

== Phát hiện vật thể và đếm sản phẩm trên băng tải

#photo(
  "assets/sick_zonecontrol_conveyor.jpeg",
  [Cảm biến quang điện SICK ZoneControl lắp giữa các đoạn băng tải để phát hiện kiện hàng],
  width: 78%,
  source: [Ảnh ứng dụng trong tài liệu _Leading edge detection on conveying equipment_, trang 6, SICK @sick_leading_edge_detection.],
  alt: "Ảnh cận cảnh cảm biến quang điện màu xanh được lắp giữa hai đoạn băng tải, với các kiện hàng đi qua hai phía.",
)

Cảm biến trong hình là một thiết bị thương mại tích hợp quang học, đầu thu và ngõ ra công nghiệp; tài liệu hãng không công bố loại photodiode đặt bên trong. Với đầu thu thử nghiệm dùng BPW34, cấu hình thu–phát độc lập đặt LED hồng ngoại và detector ở hai phía băng tải. Khi sản phẩm che tia, dòng quang giảm và bộ so sánh tạo một cạnh logic cho PLC. Cấu hình này có biên tín hiệu lớn, ít phụ thuộc màu bề mặt và phù hợp đếm tốc độ cao. Bộ lọc quang quanh $850$ đến $950 " nm"$, hysteresis và thời gian xác nhận ngắn giúp loại nhiễu đèn nhà xưởng.

Với tốc độ băng tải $v$, chiều dài sản phẩm theo hướng chuyển động $L$ và khoảng cách tối thiểu giữa hai sản phẩm $g$, thời gian che tia và tần số sự kiện xấp xỉ

$
  t_("block") = L / v,
  quad f_("event,max") approx v / (L + g).
$ <eq:conveyor-rate>

Băng thông analog và tốc độ lấy mẫu phải lớn hơn nhiều lần $f_("event,max")$ để giữ được cạnh xung. Nếu dùng photodiode có góc thu rộng như BPW34, ống chuẩn trực hoặc khẩu độ cơ khí giúp tránh detector nhìn thấy ánh sáng đi vòng quanh vật thể.

== Encoder quang đo vị trí và tốc độ

#photo(
  "assets/optical_encoder_disk.jpg",
  [Đĩa định vị quang dùng các vùng tương phản để mã hóa vị trí góc],
  width: 72%,
  source: [Ảnh: Amada44, Wikimedia Commons, CC BY-SA 3.0 @commons_encoder_disk.],
  alt: "Ảnh một đĩa định vị quang tròn với các mốc số và vùng tương phản quanh chu vi.",
)

Encoder quang thường dùng hai cách mã hóa. Loại tuyệt đối bố trí nhiều vùng tương phản để mỗi góc có một mã riêng; loại gia tăng dùng các khe sáng–tối để biến chuyển động quay thành chuỗi xung. Với encoder gia tăng, hai kênh A và B lệch pha $90 degree$ xác định chiều quay, còn kênh Z tạo mốc một vòng. Nếu đĩa có $N$ xung trên vòng và đếm được $Delta n$ xung trong khoảng $Delta t$, tốc độ là

$ n_("rpm") = (60 Delta n) / (N Delta t). $ <eq:encoder-speed>

Độ lệch pha, độ rộng khe, căn chỉnh LED–đĩa–detector và thời gian đáp ứng quyết định sai số cạnh xung. Một BPW34 đơn có thể dùng trong bộ đếm khe cơ bản, nhưng encoder độ phân giải cao thường cần photodiode nhiều phần tử có vị trí chip chính xác và độ đồng đều giữa các kênh. Hamamatsu nhấn mạnh chính hai yêu cầu này đối với encoder trong tự động hóa nhà máy @hamamatsu_si_photodiodes.

== Đọc mã vạch, kiểm tra màu và phân tích hạt

#photo(
  "assets/sick_barcode_scanner_conveyor.jpg",
  [Đầu đọc mã vạch laser SICK CLV lắp cố định bên cạnh băng tải],
  width: 82%,
  source: [Ảnh ứng dụng: SICK Inc., _Flexible Barcode Scanners for the Food Processing Industry_ @sick_barcode_scanners.],
  alt: "Ảnh đầu đọc mã vạch công nghiệp SICK màu xanh lắp cạnh băng tải; vạch laser đỏ quét qua mã trên thùng nhựa đang chuyển động.",
)

Đầu đọc mã vạch chiếu LED hoặc laser lên bề mặt, thu ánh sáng phản xạ và biến các vùng đen–trắng thành chuỗi biên độ theo thời gian. Tốc độ đáp ứng và độ đồng đều vùng nhạy ảnh hưởng trực tiếp đến độ rộng vạch đo được. BPW34 có thể làm đầu thu cho mô hình quét một điểm; sản phẩm công nghiệp thường tích hợp thấu kính, lọc ánh sáng nền và detector nhỏ hơn để đạt băng thông cao.

Trong kiểm tra màu, một photodiode silicon chỉ đo tích phân phổ của ánh sáng qua hàm đáp ứng $S(lambda)$. Muốn tách RGB phải dùng ba kênh có bộ lọc hoặc cảm biến màu tích hợp. Trong máy phân tích kích thước hạt, phân bố cường độ tán xạ theo góc mang thông tin về kích thước; vì vậy mảng photodiode nhiều phần tử phù hợp hơn một BPW34 đơn. Hamamatsu cho biết cấu hình tán xạ laser có thể đo hạt đang chảy trong dải từ nanomet đến micromet khi dùng hệ detector chuyên dụng @hamamatsu_si_photodiodes.

== Đầu báo khói quang học

#photo(
  "assets/smoke_detector_open.jpg",
  [Buồng quang của đầu báo khói được mở, lộ phần tử phát và phần tử thu quang],
  width: 82%,
  source: [Ảnh: Franz van Duns, Wikimedia Commons, CC BY-SA 4.0 @commons_optical_smoke.],
  alt: "Ảnh bảng mạch đầu báo khói với buồng quang màu đen đã mở, để lộ hai linh kiện quang đặt lệch hướng nhau.",
)

Các vách đen trong buồng quang chặn ánh sáng môi trường và đường truyền trực tiếp giữa LED với photodiode. Khi khói đi vào buồng, các hạt tán xạ một phần ánh sáng về phía photodiode, làm dòng quang tăng. Hệ đo thực tế phải bù lão hóa LED, phát hiện bụi bám và kiểm tra định kỳ. BPW34 nhạy tốt quanh bước sóng LED IR phổ biến, nhưng một đầu báo đạt chuẩn an toàn còn phụ thuộc hình học buồng quang, thuật toán, chức năng tự kiểm tra và chứng nhận; chỉ thay detector không tạo thành thiết bị báo cháy đạt chuẩn.

== Bộ thu thông tin quang và giám sát công suất

#photo(
  "assets/fiberoptic_receiver.jpg",
  [Cấu trúc bên trong một mô-đun thu quang: chip PIN photodiode, mạch đầu vào và sợi quang],
  width: 82%,
  source: [Ảnh: Boborama, Wikimedia Commons, CC BY 4.0 @commons_fiber_receiver.],
  alt: "Ảnh macro bên trong mô-đun thu quang với chip photodiode nhỏ, dây bond, mạch tích hợp và sợi quang ghép vào vỏ.",
)

Ở đầu thu quang, photodiode biến chuỗi xung ánh sáng thành dòng AC; TIA khuếch đại dòng và mạch sau khôi phục mức logic. Ví dụ, AD8015 là TIA chuyên dụng cho bộ thu sợi quang đến $155 " Mbit/s"$, cho thấy băng thông, nhiễu đầu vào và điện dung detector phải được thiết kế như một hệ thống thống nhất @analog_ad8015.

BPW34 có đáp ứng đến khoảng $1100 " nm"$ và thời gian lên điển hình $100 " ns"$ trong điều kiện datasheet. Nó phù hợp các liên kết quang không gian tự do, sợi nhựa hoặc giám sát nguồn khả kiến/NIR ở tốc độ vừa. Nó không nhận cửa sổ $1310/1550 " nm"$, không có vỏ ghép sợi chính xác và điện dung tương đối lớn; bộ thu viễn thông vì vậy dùng InGaAs PIN/APD và TIA chuyên dụng.

#callout(
  [Ranh giới áp dụng],
  [
    “Ứng dụng của photodiode” không đồng nghĩa “BPW34 dùng tốt cho mọi ứng dụng”. BPW34 phù hợp nhất khi nguồn nằm trong $430$ đến $1100 " nm"$, tốc độ ở mức vài megahertz hoặc thấp hơn và cơ khí cho phép vỏ xuyên lỗ. UV sâu, viễn thông $1310/1550 " nm"$, encoder nhiều kênh độ phân giải cao và phép đo cực yếu cần detector khác.
  ],
  tone: "amber",
)
