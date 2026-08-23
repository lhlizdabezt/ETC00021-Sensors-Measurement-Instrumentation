#import "../config.typ": *

= KIỂM CHỨNG, KẾT QUẢ VÀ PHẠM VI CÔNG BỐ

== Bằng chứng hiện có

#tbl(
  standard-table(
    columns: (2.45cm, 2.65cm, 3.35cm, 1fr),
    cell-head([Hạng mục]),
    cell-head([Bằng chứng]),
    cell-head([Có thể kết luận]),
    cell-head([Không được suy diễn]),
    cell([Firmware camera]),
    cell([Clean build; flash 43%; global RAM 19%]),
    cell([Có thể biên dịch firmware]),
    cell([FPS, nhiệt độ, latency, heap cực tiểu]),
    cell([Firmware node]),
    cell([Clean build; 305.560 byte flash; 24.684 byte RAM tĩnh]),
    cell([Có thể biên dịch node]),
    cell([Jitter 500 ms và độ chính xác sensor]),
    cell([Sơ đồ nguyên lý node]),
    cell([Bản xuất Altium do Nguyễn Tuấn Kiệt thực hiện]),
    cell([Thể hiện các khối và ý định nối nguồn, I²C, ADC]),
    cell([Kết quả kiểm tra quy tắc điện, điện áp và dạng sóng trên mạch thật]),
    cell([Giao diện web]),
    cell([Kiểm tra layout/endpoints mô phỏng]),
    cell([Bố cục camera/AI tồn tại]),
    cell([Thông lượng Wi-Fi/camera trên bo thật]),
    cell([Chính sách source]),
    cell([Kiểm tra tĩnh driver riêng]),
    cell([Driver cảm biến tách mô-đun]),
    cell([Mọi runtime đều là mã tự viết]),
  ),
  [Diễn giải đúng phạm vi bằng chứng QA hiện có. @release340],
)

Thư viện cảm biến không được cài từ Arduino Library Manager trong release hiện hành. Tuy nhiên, `Arduino.h`, `Wire.h`, `WiFi.h`, `WebServer.h`, `esp_camera.h`, `FS.h`, `SD_MMC.h` thuộc board core; TensorFlow Lite Micro là runtime bên thứ ba được vendor. Báo cáo không nhận toàn bộ runtime là thư viện tự viết.

#fig(
  framed-image("assets/Screenshot 2026-08-20 013940.png", height: 9.2cm),
  [GUI nạp firmware và tiến trình log, dùng thay batch script. Một hình được giữ để chứng minh cả giao diện lẫn khả năng truy vết thao tác nạp. Nguồn: nhóm thực hiện.],
)

== Giao thức nghiệm thu phần cứng

Nếu giá trị chuẩn là $x_("ref")$ và giá trị của hệ thống là $x_("m")$, sai số tuyệt đối và tương đối cần ghi theo

$
  Delta x = abs(x_("m")-x_("ref")), quad epsilon_("r") = frac(100 Delta x, abs(x_("ref"))) " %".
$ <eq:error>

Với $n$ phép đo lặp lại, độ rộng khoảng tin cậy xấp xỉ được trình bày dưới dạng

$
  "CI"_(1-alpha) = [overline(x)-t_(1-alpha/2,n-1) frac(s_x, sqrt(n)), overline(x)+t_(1-alpha/2,n-1) frac(s_x, sqrt(n))].
$ <eq:ci>

Đối với scheduler định danh $T_0=500 " ms"$, độ lệch mỗi chu kỳ là $e_k=t_k-t_(k-1)-T_0$ và jitter quan sát được là

$ J = "max"_k abs(e_k). $ <eq:jitter>

Hai chỉ số này chỉ được báo cáo sau khi đo timestamp hoặc logic analyzer; compile thành công không chứng minh jitter đã đạt yêu cầu.

#tbl(
  standard-table(
    columns: (2.6cm, 4.25cm, 1fr),
    cell-head([Phép thử]),
    cell-head([Cách thực hiện]),
    cell-head([Đầu ra phải lưu]),
    cell([OLED scheduler]),
    cell([Đo ít nhất 100 chu kỳ bằng timestamp hoặc logic analyzer]),
    cell([trung bình, min–max, jitter]),
    cell([BH1750]),
    cell([So sánh với lux meter ở nhiều mức sáng]),
    cell([$E_v$, $Delta x$, $epsilon_("r")$, điều kiện]),
    cell([MKE-S13/MKE-S12]),
    cell([Đo ít nhất 30 mẫu tại mỗi mốc khô/ướt và ít nhất ba mức trung gian]),
    cell([raw, $overline(x)$, $s_x$, nguồn cấp, mẫu đất và thời gian ổn định]),
    cell([Camera/AI]),
    cell([Log video 30 phút, đo MJPEG và inference]),
    cell([FPS, $p_(50)$/$p_(95)$, heap/PSRAM]),
    cell([microSD]),
    cell([Mount FAT32, ghi/đọc JPEG+metadata, quota]),
    cell([checksum, log lỗi]),
    cell([Model]),
    cell([Held-out/field có nhãn người kiểm tra]),
    cell([precision, recall, $F_1$, confusion matrix, OOD]),
  ),
  [Giao thức tối thiểu trước khi nhận kết quả là thực nghiệm],
)

== Đánh giá kỹ thuật

Tỷ lệ đóng góp của một đại lượng vào kết luận chỉ đáng tin khi đường đo, đơn vị, hiệu chuẩn và điều kiện thử được lưu cùng kết quả. Tương tự, một nhãn AI có confidence cao vẫn không phải chẩn đoán bệnh nếu ảnh chưa đạt chất lượng quang học hoặc mẫu nằm ngoài miền dữ liệu. Các giới hạn này được giữ lại nhằm tránh biến một nguyên mẫu học phần thành tuyên bố vượt phạm vi bằng chứng.

Đối với chuỗi ảnh, tỷ lệ reject cũng cần được lưu vì đó là một chỉ dấu quan trọng của chất lượng dữ liệu đầu vào:

$ r_("reject") = frac(N_("reject"), N_("capture")) dot 100 " %". $ <eq:reject>

Giá trị này không phải accuracy. Nó chỉ trả lời bao nhiêu frame đã bị loại bởi điều kiện chất lượng trước khi inference, từ đó cho phép phân biệt lỗi ảnh đầu vào với lỗi phân lớp.

#fig(
  framed-image(
    "assets/750229444_2126388154898964_2236870345366588134_n.png",
    height: 11.4cm,
  ),
  [Danh mục vật tư của nhóm; dùng để truy vết bước chuẩn bị phần cứng. Nguồn: nhóm thực hiện.],
)
