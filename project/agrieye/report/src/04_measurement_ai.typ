#import "../config.typ": *

= CƠ SỞ ĐO LƯỜNG VÀ THỊ GIÁC MÁY TÍNH

== Chuỗi đo độ rọi và cảm biến analog

BH1750 trả về giá trị raw $R$ qua I²C. Ở chế độ đo chuẩn, độ rọi quy đổi được biểu diễn bởi

$ E_v = frac(R, 1.2) " lx". $ <eq:lux>

Ký hiệu $E_v$ là độ rọi, $R$ là mã đo và đơn vị kết quả là lux. Công thức chỉ đúng theo chế độ và thời gian đo được driver cấu hình; sensor không tự cung cấp một phép đo PAR. @bh1750

Với ADC 12 bit, mã $A$ thuộc miền $[0,4095]$ và điện áp tham khảo là

$ V_("ADC") = frac(3.3 dot A, 4095). $ <eq:adc>

Đầu dò đất và mưa cần hai mốc thực nghiệm của chính đầu dò, $A_("dry")$ và $A_("wet")$. Với phép cắt miền $"clip"_(0,100)$, chỉ số hiển thị là

$
  P = "clip"_(0,100)(frac(100 dot (A-A_("dry")), A_("wet")-A_("dry"))).
$ <eq:cal>

Hai driver analog dùng cùng mô hình hiệu chuẩn nhưng không dùng cùng bộ lọc. MKE-S13 tính trung bình cộng, còn MKE-S12 loại một mẫu nhỏ nhất và một mẫu lớn nhất khi $N >= 3$:

$
  overline(A)_("S13") = frac(1, N) sum_(i=1)^N A_i, quad
  overline(A)_("S12") = frac(sum_(i=1)^N A_i - A_("min") - A_("max"), N-2).
$ <eq:analog-filter>

Mọi phần trăm chỉ có ý nghĩa khi hai mốc hiệu chuẩn khác nhau và được ghi lại cùng điều kiện thử. Nếu phép đo lặp lại $n$ lần cho giá trị $x_i$, giá trị trung bình và độ lệch chuẩn mẫu cần được lưu cùng mốc hiệu chuẩn:

$
  overline(x) = frac(1, n) sum_(i=1)^n x_i, quad s_x = sqrt(frac(1, n-1) sum_(i=1)^n (x_i-overline(x))^2).
$ <eq:repeatability>

Độ không đảm bảo chuẩn của trung bình là $u_(overline(x))=frac(s_x, sqrt(n))$. Công thức không thay cho quá trình hiệu chuẩn; nó làm rõ cách báo cáo độ lặp lại của phép đo.

Trong sketch node, cả hai kênh đặt $N=12$. MKE-S13 chờ 5 ms sau mỗi mẫu, tương ứng 60 ms; MKE-S12 chỉ chờ giữa hai mẫu liên tiếp, tương ứng 55 ms. Ký hiệu $T_w$ là tổng thời gian chờ tĩnh và $T_b$ là ngân sách còn lại trong chu kỳ:

$
  T_w = 60 " ms" + 55 " ms" = 115 " ms", quad
  T_b = 500 " ms" - T_w = 385 " ms".
$ <eq:analog-timing>

Giá trị $T_b$ chỉ là phần thời gian tối đa còn lại trong chu kỳ 500 ms; nó chưa gồm `analogRead`, phép đọc BH1750, thời gian cập nhật OLED qua I²C và overhead của firmware, nên không được xem là độ trễ đã đo trên bo. Nguyễn Tuấn Kiệt phụ trách thư viện MKE-S12 và sơ đồ nguyên lý Altium; Trần Tấn Đạt phụ trách chuẩn bị linh kiện, thư viện MKE-S13, lắp node và phần hiển thị OLED. Các trị số $A_("dry")$, $A_("wet")$ phải được lấy trên chính đầu dò tương ứng; mã nguồn của hai cảm biến không được hoán đổi dù cùng dùng mô hình hiệu chuẩn hai điểm.

== Chuỗi xử lý ảnh và lượng tử hóa

Driver Espressif hỗ trợ OV2640 và ảnh JPEG; bản triển khai dùng JPEG VGA, crop vuông trung tâm rồi resize bilinear về $96 times 96 times 3$. @esp32camera2026 Với crop cạnh $S=min(W, H)$, điểm khởi tạo là

$ (x_0,y_0)=(frac(W-S, 2),frac(H-S, 2)). $ <eq:crop>

TensorFlow Lite for Microcontrollers chạy model trên MCU nhưng bị ràng buộc bởi flash, tensor arena và toán tử hỗ trợ. @tflmesp32 Lượng tử hóa affine INT8 có thể mô tả bởi

$
  q = "clip"_(-128,127)("round"(frac(r, s))+z), quad r approx s dot (q-z).
$ <eq:int8>

Trong đó $s$ là scale, $z$ là zero-point, $r$ là giá trị thực và $q$ là giá trị nguyên INT8. Công thức mô tả biểu diễn runtime; không thay thế việc kiểm tra metadata của model xuất.

Với logit $a_k$ của $K$ lớp, xác suất lớp được viết dưới dạng

$
  p_k = frac("exp"(a_k), sum_(j=1)^K "exp"(a_j)), quad sum_(k=1)^K p_k = 1.
$ <eq:softmax>

Để không gán nhãn ép buộc cho ảnh mơ hồ, điều kiện chấp nhận dùng confidence $c=p_(1)$, margin $m=p_(1)-p_(2)$ và trạng thái chất lượng $g$. Một nhãn chỉ được chấp nhận khi

$ A(x)=1, quad c >= tau_c, quad m >= tau_m, quad g=1. $ <eq:acceptance>

Nếu một trong các điều kiện không đạt thì $A(x)=0$, giao diện hiển thị trạng thái cần kiểm tra và logger lưu record để người dùng xác nhận. Điều này tách rõ cơ chế hỗ trợ sàng lọc khỏi một tuyên bố chẩn đoán bệnh.

#ai-pipeline()

#fig(
  framed-image("assets/Screenshot 2026-08-20 020745.png", height: 9.0cm),
  [Giao diện camera/AI tối giản của nguyên mẫu. Ảnh không phải đánh giá accuracy hiện trường. Nguồn: nhóm thực hiện.],
)

== Website camera/AI cục bộ qua Wi-Fi

ESP32-CAM ưu tiên kết nối station; nếu không kết nối được, firmware chuyển sang access point và công bố `networkIp` cho thiết bị cùng mạng. Vì vậy, URL truy cập là `http://<IP-ESP32-CAM>/`, không phải `localhost` trên điện thoại hoặc máy tính. Firmware phục vụ HTML/API ở cổng 80, chuyển `/stream` sang MJPEG cổng 81 và chỉ chạy inference khi nhận `POST /api/infer`; cách tách này tránh để suy luận liên tục làm gián đoạn stream. Các con số FPS hoặc latency chỉ được báo cáo sau khi đo trên bo mạch. @espressif2025

#fig(
  framed-image("assets/phone_web_20260820_234617.jpg", height: 12.8cm),
  [Điện thoại truy cập trang camera/AI của ESP32-CAM tại `192.168.4.1` ở chế độ access point. Ảnh chứng minh đường web cục bộ và giao diện hiển thị kết quả của một lượt inference; nhãn trên màn hình không là ground truth và không được dùng để suy ra accuracy hiện trường. Nguồn: nhóm chụp ngày 20/08/2026.],
)

== Xây dựng và kiểm định model từ tệp huấn luyện

Notebook lưu dữ liệu đầu vào, nhật ký huấn luyện, chỉ tiêu của từng mô hình ứng viên và báo cáo lượng tử hóa. Quy trình không chọn checkpoint chỉ theo accuracy ảnh sạch. Mỗi record được chuẩn hóa nhãn, kiểm tra ảnh trùng bằng hash, sau đó tách train, validation và held-out theo record độc lập. New Plant Diseases Dataset hỗ trợ học đặc trưng bệnh ở miền ảnh sạch, trong khi PlantWild, PlantDoc và PlantSeg bổ sung sai khác về nền, ánh sáng, góc chụp hoặc annotation. Sự chênh lệch miền này là lý do phải giữ một tập stress giống OV2640 và một tập field tách biệt, thay vì suy diễn hiệu năng ngoài thực địa từ tập ảnh nền sạch. @hughes2015 @mohanty2016 @kagglePlantVillage @kagglePlantWild @kagglePlantDoc @kagglePlantSeg @agriEyeExport2026

Notebook tái lập của nhóm được công bố tại #link("https://www.kaggle.com/code/luonghailong/agrieye-esp32-plant-disease-tinyml")[Kaggle: AgriEye ESP32 Plant Disease TinyML]. Liên kết này phục vụ truy vết quy trình xây dựng model; các số liệu trong báo cáo vẫn được đối chiếu với artifact xuất cố định. @agriEyeKaggle2026

#fig(
  framed-image("assets/dataset_inventory_from_export.png", height: 9.8cm),
  [Quy mô các nguồn và partition ghi trong artifact xuất model. PlantVillage chiếm ưu thế về số mẫu; do đó không dùng một accuracy gộp để thay cho đánh giá đa miền. Biểu đồ do nhóm dựng lại từ `dataset_inventory.csv` của artifact. @agriEyeExport2026],
)

Với một candidate $h$, không chỉ số nào được tách khỏi miền kiểm tra. Khoảng suy giảm từ ảnh sạch sang ảnh stress và độ chênh sau lượng tử hóa lần lượt được theo dõi bằng

$
  Delta_A = A_("clean") - A_("stress"), quad
  Delta_("INT8") = F_1("INT8") - F_1("float").
$ <eq:domain-gap>

Một $Delta_A$ lớn cho biết model nhạy với biến dạng miền ảnh; còn $Delta_("INT8")$ gần $0$ chỉ cho thấy lượng tử hóa ít làm giảm chỉ tiêu trên partition đang xét, không chứng minh model đã phù hợp hiện trường. Tập candidate được huấn luyện theo các pha head-adapted, upper-block-adapted và full-backbone-adapted; checkpoint được chọn dựa trên tiêu chí đa miền đã ghi trong artifact, không phải từ thao tác chỉnh tay sau khi nhìn held-out.

#fig(
  framed-image("assets/candidate_metrics_from_export.png", height: 9.8cm),
  [So sánh macro-F1 của các candidate theo ba miền đánh giá. Candidate full-backbone-adapted được artifact chọn nhưng chỉ số field vẫn thấp; đây là bằng chứng phản bác việc công bố model như bộ chẩn đoán triển khai. Biểu đồ do nhóm dựng lại từ `candidate_metrics.csv`. @agriEyeExport2026],
)

#pseudocode([Mã giả 2 — Quy trình build model có cổng chất lượng], [
  1. Chuẩn hóa lớp, loại record trùng hoặc xung đột nhãn; khóa split train/validation/held-out. #linebreak()
  2. Huấn luyện theo từng pha fine-tuning; lưu seed, số epoch, learning-rate và checkpoint. #linebreak()
  3. Đánh giá macro-F1 trên clean, OV2640-stress và field; không dùng held-out để chọn pha. #linebreak()
  4. Xuất INT8, kiểm tra tensor metadata, rồi so sánh float–INT8 trên đúng partition. #linebreak()
  5. Chỉ phát hành firmware khi các cổng field, lượng tử hóa và unknown-rejection cùng đạt; nếu không, gắn `REVIEW_REQUIRED`.
])

#fig(
  framed-image("assets/training_history_from_export.png", height: 9.8cm),
  [Lịch sử accuracy và loss theo pha tối ưu ghi trong `training_history.csv`. Đường validation không đủ để thay thế đánh giá field độc lập; hình được dùng để truy vết quá trình học, không phải để chọn kết quả đẹp nhất. Biểu đồ do nhóm dựng lại từ artifact. @agriEyeExport2026],
)

Bản ghi huấn luyện cho thấy checkpoint `full_backbone_adapted` đạt macro-F1 $0.915$ trên PlantVillage clean nhưng chỉ $0.435$ ở OV2640 stress và $0.119$ ở field-combined. Với INT8, macro-F1 của field subset là $0.122$, held-out là $0.139$, còn AUROC unknown-rejection held-out là $0.516$. Vì các cổng field và unknown-rejection không đạt, trạng thái cuối cùng của tệp bàn giao là `REVIEW_REQUIRED`; firmware không được xem là đã được phê duyệt cho quyết định bệnh học. @agriEyeExport2026

#tbl(
  standard-table(
    columns: (3.7cm, 2.45cm, 2.45cm, 1fr),
    cell-head([Partition / định dạng]),
    cell-head([Accuracy]),
    cell-head([Macro-F1]),
    cell-head([Ý nghĩa báo cáo]),
    cell([PlantVillage clean, float]),
    cell([0,916]),
    cell([0,915]),
    cell([Miền ảnh sạch; không thay thế field]),
    cell([OV2640 stress, float]),
    cell([0,447]),
    cell([0,435]),
    cell([Độ suy giảm miền rõ rệt]),
    cell([Field-combined, float]),
    cell([0,135]),
    cell([0,119]),
    cell([Không đạt cổng triển khai]),
    cell([Field subset, INT8]),
    cell([0,136]),
    cell([0,122]),
    cell([INT8 không sửa sai khác miền]),
    cell([Held-out, INT8]),
    cell([0,164]),
    cell([0,139]),
    cell([Chỉ tiêu khóa cuối độc lập]),
  ),
  [Tóm tắt chỉ tiêu từ artifact xuất model; trạng thái tổng: `REVIEW_REQUIRED`. @agriEyeExport2026],
)

#tbl(
  standard-table(
    columns: (3.0cm, 4.0cm, 1fr),
    cell-head([Biến dạng mô phỏng]),
    cell-head([Mục đích trong notebook]),
    cell-head([Giới hạn diễn giải]),
    cell([Mờ và giảm tương phản]),
    cell([Stress khả năng giữ biên lá khi ảnh OV2640 mất nét hoặc thiếu sáng]),
    cell([Không thay thế ảnh ESP32-CAM có nhãn]),
    cell([Nén JPEG]),
    cell([Kiểm tra nhạy cảm với blocking và sai lệch màu của ảnh nén]),
    cell([Không đo thông lượng camera thật]),
    cell([Phơi sáng, màu và resize]),
    cell([Stress chuỗi crop--resize--INT8 theo tham số có kiểm soát]),
    cell([Không là phép đo hiện trường]),
  ),
  [Các phép biến dạng mô phỏng điều kiện ảnh OV2640, tách rõ từng phép thử và giới hạn diễn giải. @agriEyeExport2026],
)

#fig(
  framed-image("assets/model_crop_confusion_matrix.png", height: 10.8cm),
  [Ma trận nhầm lẫn ở mức crop của candidate đã xuất. Ma trận cần được đọc cùng macro-F1 theo miền; các ô chéo trên crop không phủ nhận kết quả field-combined thấp. Nguồn: output notebook của nhóm. @agriEyeExport2026],
)

== Vòng dữ liệu microSD có người kiểm tra

microSD FAT32 được dùng để lưu ảnh JPEG và metadata của mẫu khó. Trường `human_label` khởi tạo rỗng; nhãn dự đoán không được dùng làm ground truth. Sau khi người dùng hoặc chuyên gia xác nhận, record mới được đi qua bước deduplicate, ánh xạ nhãn và kiểm tra rò rỉ giữa train/validation/held-out. Cơ chế này phù hợp với mục tiêu giảm sai khác giữa ảnh camera thực tế và dữ liệu phát triển model.

#pseudocode([Mã giả 1 — Chuỗi thu mẫu có người kiểm tra], [
  1. Thu frame JPEG, kiểm tra sáng, tương phản và biên ảnh. #linebreak()
  2. Nếu chất lượng không đạt: lưu `quality_reject`, không gán nhãn bệnh. #linebreak()
  3. Nếu ảnh đạt: crop, resize, lượng tử hóa và chạy inference INT8. #linebreak()
  4. So sánh confidence/margin với ngưỡng; đưa mẫu mơ hồ vào trạng thái `unknown`. #linebreak()
  5. Lưu JPEG và metadata; chỉ sau xác nhận `human_label` mới xét tái sử dụng cho dữ liệu.
])

#fig(
  framed-image-cover("assets/microSD_32gb_20260820_233939.jpg", 10.8cm),
  [Thẻ microSD SanDisk Ultra dung lượng danh định 32 GB chuẩn bị cho vòng thu mẫu khó. Ảnh xác nhận phần cứng có mặt; FAT32, mount, thông lượng ghi và độ bền phải được kiểm tra bằng log riêng trước khi xem là kết quả thực nghiệm. Nguồn: nhóm chụp ngày 20/08/2026.],
)
