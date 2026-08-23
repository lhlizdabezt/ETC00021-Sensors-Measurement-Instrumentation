#import "../config.typ": pseudocode

= KẾT LUẬN VÀ HƯỚNG PHÁT TRIỂN

== Kết luận

AgriEye được hoàn thiện như một nguyên mẫu hai node có ranh giới rõ. NodeMCU-32S đảm nhiệm chuỗi đo MKE-S12, MKE-S13 và BH1750, lọc/hiệu chuẩn rồi hiển thị trên OLED SH1106. ESP32-CAM đảm nhiệm JPEG, tiền xử lý $96 times 96 times 3$, suy luận INT8 theo yêu cầu, website cục bộ qua Wi-Fi và lưu mẫu khó vào microSD. Cách tách này giữ cho stream camera không cạnh tranh với chu kỳ đo 500 ms và giúp từng khối có điều kiện nghiệm thu riêng.

Nhóm phân công theo sản phẩm bàn giao: Nguyễn Tuấn Kiệt viết thư viện MKE-S12 và thiết kế sơ đồ nguyên lý node bằng Altium Designer; Trần Tấn Đạt chuẩn bị, kiểm kê linh kiện, viết thư viện MKE-S13, lắp node và hoàn thiện phần hiển thị OLED; Lương Hải Long xây dựng dữ liệu, notebook Kaggle, mô hình TensorFlow Lite Micro, firmware ESP32-CAM, website cục bộ và vòng lưu mẫu microSD. Bản xuất Altium được dùng để trình bày cấu trúc nối dây; báo cáo không công bố kết quả kiểm tra quy tắc điện khi chưa có tệp dự án gốc hoặc biên bản kiểm tra từ Altium Designer.

Kết quả mô hình được công bố đúng phạm vi. Mô hình được chọn để xuất đạt macro-F1 $0.915$ trên PlantVillage clean nhưng chỉ $0.435$ trên OV2640-stress và $0.119$ trên field-combined; AUROC unknown-rejection held-out bằng $0.516$. Do đó tệp bàn giao giữ trạng thái `REVIEW_REQUIRED`. Cổng phát hành có thể biểu diễn bằng

$
  G = g_("field") dot g_("INT8") dot g_("unknown"), quad g_i in \{0,1\},
$ <eq:release-gate>

và chỉ khi $G=1$ model mới đủ điều kiện xem xét phát hành. Ở bản hiện hành $G=0$; giao diện phải ưu tiên `unknown/review required` thay vì ép gán tên bệnh. Kết luận này nhất quán với dữ liệu, không biến accuracy ảnh sạch thành tuyên bố chẩn đoán ngoài hiện trường.

== Hạn chế và phạm vi hiệu lực

Ảnh giao diện, kết quả clean build, bản xuất sơ đồ nguyên lý Altium và ảnh lắp ráp cho thấy các khối đã được thiết kế, biên dịch và lắp thành nguyên mẫu. Những bằng chứng này chưa đủ để kết luận độ chính xác cảm biến, FPS, độ trễ hoặc hiệu năng nhận diện bệnh trên cây thật. Trị số phần trăm của MKE-S12/MKE-S13 chỉ có ý nghĩa sau khi mốc khô--ướt được lấy trên chính đầu dò. Tương tự, nhãn AI chỉ là tín hiệu sàng lọc nếu chưa có `human_label` và protocol đánh giá khóa trước.

Độ trễ đầu cuối cần được phân rã để không quy mọi hiện tượng lag cho mô hình:

$
  T_("event") = T_("capture") + T_("preprocess") + T_("inference")
  + T_("log") + T_("network").
$ <eq:event-latency>

Mỗi hạng tử phải được báo cáo bằng $p_(50)$ và $p_(95)$ trên cùng cấu hình nguồn, Wi-Fi và thẻ nhớ. Với node cảm biến, độ lệch chu kỳ $e_k=t_k-t_(k-1)-500\ "ms"$ phải được đo bằng timestamp hoặc logic analyzer; build sạch không thay thế phép đo này.

== Hướng phát triển

#pseudocode([Quy trình nghiệm thu cho một lượt suy luận], [
  1. Khóa firmware, model, hash artifact và cấu hình camera. #linebreak()
  2. Thu ảnh; ghi điều kiện sáng, khoảng cách và trạng thái chất lượng. #linebreak()
  3. Chạy INT8 theo yêu cầu; lưu confidence, margin và thời gian từng pha. #linebreak()
  4. Nếu cổng chấp nhận không đạt, lưu `unknown`; không tự tạo ground truth. #linebreak()
  5. Chỉ đưa record có `human_label` vào tập dữ liệu sau khi khử trùng lặp và khóa split.
])

Ưu tiên kế tiếp là thu ảnh cây cà chua trong cấu hình trình diễn thực tế, với khoảng cách và ánh sáng được ghi nhận, rồi xây dựng tập field có nhãn người kiểm tra. Tỷ lệ bao phủ của khâu xác nhận được theo dõi bằng

$
  C_("review") = frac(N_("verified"), N_("stored")) times 100\%,
$ <eq:review-coverage>

đi cùng macro-F1, confusion matrix và tỷ lệ reject. Nhóm chỉ thay model khi chỉ tiêu trên tập khóa cải thiện mà độ bao phủ không giảm xuống mức phi thực dụng. Ở phần cứng, các phép thử khởi động lạnh, mất I²C/ADC, thiếu microSD và nguồn yếu phải xác nhận hệ thống báo đúng lỗi, không treo và không ghi một phép đo hoặc nhãn thiếu bằng chứng.
