#import "config.typ": *

#set document(
  title: "Báo cáo công việc cá nhân - AgriEye",
  author: "Lương Hải Long - 22207056",
  keywords: ("ESP32-CAM", "TinyML", "Plant disease", "Kaggle", "TFLM"),
)
#set page(
  paper: "a4",
  margin: (top: 2cm, bottom: 2cm, left: 2.5cm, right: 2cm),
)
#set text(
  font: "Times New Roman",
  size: 13pt,
  lang: "vi",
  top-edge: 0.8em,
  bottom-edge: -0.2em,
)
#set par(
  justify: true,
  leading: 0.50em,
  first-line-indent: (amount: 1.25cm, all: true),
)
#set heading(numbering: "1.1.1")
#set math.equation(numbering: "(1)")
#set figure(gap: 0.35em)
#set figure.caption(separator: [: ])
#show link: set text(fill: blue)
#show link: underline
#show ref: it => {
  if it.element == none { return it }
  set text(fill: blue)
  it
}
#show cite: it => {
  show regex("[0-9]+"): set text(fill: blue)
  it
}
#show figure.caption: caption-style

#show heading.where(level: 1): it => [
  #pagebreak(weak: true)
  #v(0.05cm)
  #align(center)[#text(
    16pt,
    weight: "bold",
  )[CHƯƠNG #counter(heading).display()]]
  #v(0.10cm)
  #align(center)[#text(15pt, weight: "bold")[#it.body]]
  #v(0.12cm)
  #align(center)[#rect(width: 7cm, height: 0.7pt, fill: ink)]
  #v(0.22cm)
]
#show heading.where(level: 2): it => block(width: 100%, breakable: true)[
  #set par(first-line-indent: 0pt, justify: false)
  #v(0.10cm)
  #text(13.5pt, weight: "bold")[#counter(heading).display(). #it.body]
  #v(0.05cm)
]
#show heading.where(level: 3): it => block(width: 100%, breakable: true)[
  #set par(first-line-indent: 0pt, justify: false)
  #v(0.07cm)
  #text(
    13pt,
    weight: "bold",
    style: "italic",
  )[#counter(heading).display(). #it.body]
  #v(0.03cm)
]

#let personal-cover() = [
  #set page(numbering: none, footer: none)
  #rect(width: 100%, height: 100%, stroke: 2.2pt + ink, inset: 7pt)[
    #rect(width: 100%, height: 100%, stroke: 0.7pt + ink, inset: 16pt)[
      #set par(first-line-indent: 0pt, justify: false, leading: 0.34em)
      #align(center)[
        #text(
          size: 12.8pt,
          weight: "bold",
        )[ĐẠI HỌC QUỐC GIA THÀNH PHỐ HỒ CHÍ MINH]
        #linebreak()
        #text(size: 12.8pt, weight: "bold")[TRƯỜNG ĐẠI HỌC KHOA HỌC TỰ NHIÊN]
        #v(0.08cm)
        #text(size: 12.2pt, weight: "bold")[KHOA ĐIỆN TỬ – VIỄN THÔNG]
        #v(1.45cm)
        #text(size: 14.5pt, weight: "bold")[BÁO CÁO CÔNG VIỆC CÁ NHÂN]
        #v(0.55cm)
        #text(
          size: 16.5pt,
          weight: "bold",
          fill: blue,
        )[AGRIEYE — AI NHÚNG CHO HỆ THỐNG IOT]
        #v(0.34cm)
        #title-rule(width: 10.8cm, thickness: 0.75pt)
        #v(0.36cm)
        #text(size: 17pt, weight: "bold")[HỆ THỐNG GIÁM SÁT MÔI TRƯỜNG]
        #linebreak()
        #text(size: 17pt, weight: "bold")[VÀ NHẬN DIỆN BỆNH LÁ CÂY TẠI BIÊN]
        #v(0.35cm)
        #text(
          size: 11.5pt,
          style: "italic",
          fill: gray-4,
        )[Cá nhân phụ trách camera, dữ liệu và thị giác máy tính]
      ]
      #v(1.35cm)
      #grid(
        columns: (4.2cm, 0.35cm, 1fr),
        row-gutter: 6pt,
        [#strong[Sinh viên thực hiện]], [:], [LƯƠNG HẢI LONG],
        [#strong[Mã số sinh viên]], [:], [22207056],
        [#strong[Lớp]], [:], [24DTV_DKD3],
        [#strong[Học phần]], [:], [Cảm biến, đo, máy đo],
        [#strong[Giảng viên phụ trách]], [:], [ThS. LÊ TRUNG KHANH],
      )
      #v(1fr)
      #align(center)[#text(
        size: 11.5pt,
        weight: "bold",
      )[THÀNH PHỐ HỒ CHÍ MINH — THÁNG 08 NĂM 2026]]
    ]
  ]
  #pagebreak()
]

#personal-cover()

#set page(numbering: "i", footer: page-footer)
#counter(page).update(1)
#unnumbered-chapter([LỜI CAM KẾT CÁ NHÂN])
Tôi, Lương Hải Long, xác nhận báo cáo này trình bày đúng phần việc cá nhân: xây dựng dữ liệu và notebook Jupyter/Kaggle; huấn luyện, đánh giá và xuất mô hình TensorFlow Lite INT8; phát triển firmware ESP32-CAM, kết nối Wi-Fi, website camera/AI trong mạng nội bộ và vòng lưu mẫu microSD; chuẩn bị cây cà chua và kịch bản trình diễn. Thư viện MKE-S12 và sơ đồ nguyên lý Altium của node cảm biến do Nguyễn Tuấn Kiệt thực hiện; thư viện MKE-S13, việc chuẩn bị và lắp node, cùng phần hiển thị OLED do Trần Tấn Đạt thực hiện. Các đầu ra này không được tính vào đóng góp cá nhân của tôi. @teacherreq2026

Các kết quả chỉ được diễn giải trong phạm vi các tệp bàn giao và bằng chứng có thể kiểm tra. Chỉ tiêu accuracy hiện trường, latency suy luận, FPS và độ bền thẻ nhớ chưa được đo theo quy trình thử trên phần cứng sẽ không được trình bày như số liệu thực nghiệm. @release340
#pagebreak()

#unnumbered-chapter([TÓM TẮT])
Tôi phụ trách nhánh thị giác máy tính và ESP32-CAM của AgriEye. Công việc bắt đầu từ quản trị provenance của bốn nguồn dữ liệu, kiểm tra trùng lặp/xung đột nhãn và khóa train--validation--held-out. Notebook Jupyter chạy trên Kaggle ghi inventory, lịch sử huấn luyện theo pha, candidate metrics, metadata lượng tử hóa và cổng unknown-rejection; model được xuất ở định dạng TensorFlow Lite INT8 để tích hợp với TensorFlow Lite for Microcontrollers. Candidate được chọn đạt macro-F1 $0.915$ trên PlantVillage clean, nhưng giảm còn $0.435$ ở OV2640-stress và $0.119$ ở field-combined; AUROC unknown-rejection held-out bằng $0.516$. Vì vậy artifact được bàn giao ở trạng thái `REVIEW_REQUIRED`, không được công bố như bộ chẩn đoán bệnh ngoài hiện trường.

Ở lớp triển khai, firmware ESP32-CAM thu JPEG, crop vuông, resize về $96 times 96 times 3$, suy luận theo yêu cầu và trả JSON cho website cục bộ. Thiết bị ưu tiên Wi-Fi station, tự chuyển sang access point khi cần; người dùng truy cập bằng địa chỉ IP của ESP32-CAM, không dùng `localhost` trên điện thoại. MJPEG được tách sang cổng 81, còn trang điều khiển/API ở cổng 80 để giảm cạnh tranh tài nguyên. Mẫu mơ hồ được lưu JPEG và metadata trên microSD FAT32; `human_label` khởi tạo rỗng và chỉ được bổ sung sau kiểm tra. Cây cà chua được chuẩn bị làm đối tượng trình diễn thực tế, nhưng ảnh của lượt demo chỉ được dùng cho đánh giá khi có nhãn người xác nhận và điều kiện chụp được ghi lại. Báo cáo trình bày cả kết quả đạt được lẫn giới hạn chưa đo, nhằm bảo đảm phần việc cá nhân có thể kiểm tra và không vượt quá bằng chứng.
#noindent[*Từ khóa:* Computer Vision, Kaggle, TensorFlow Lite Micro, ESP32-CAM, Wi-Fi cục bộ, microSD.]
#pagebreak()

#unnumbered-chapter([MỤC LỤC])
#set text(size: 13pt)
#set par(leading: 0.50em, first-line-indent: 0pt)
#outline(title: none, depth: 3)
#pagebreak()

#unnumbered-chapter([DANH SÁCH HÌNH])
#set text(size: 13pt)
#set par(leading: 0.50em, first-line-indent: 0pt)
#outline(title: none, target: figure.where(kind: image))
#pagebreak()

#unnumbered-chapter([DANH SÁCH BẢNG])
#set text(size: 13pt)
#set par(leading: 0.50em, first-line-indent: 0pt)
#outline(title: none, target: figure.where(kind: table))
#pagebreak()

#set par(
  justify: true,
  leading: 0.50em,
  first-line-indent: (amount: 1.25cm, all: true),
)
#set page(numbering: "1", footer: page-footer)
#counter(page).update(1)
#counter(heading).update(0)

= PHẠM VI CÔNG VIỆC CÁ NHÂN

== Ranh giới trách nhiệm

Vai trò cá nhân tập trung vào nhánh camera và thị giác máy tính. Đầu vào là JPEG từ OV2640; đầu ra là nhãn sàng lọc, confidence, trạng thái chấp nhận/từ chối và record microSD. Nhánh này tách khỏi node cảm biến để stream Wi-Fi, camera và tensor arena không cạnh tranh với việc đo I²C/ADC. Node cảm biến tự đọc ADC/I²C và cập nhật OLED theo chu kỳ 500 ms; node này không truyền telemetry sang ESP32-CAM. Ranh giới được xác định theo sản phẩm đã bàn giao, không theo mô tả chung chung. @espressif2025 @teacherreq2026

#tbl(
  standard-table(
    columns: (1.45cm, 5.1cm, 1fr),
    cell-head([Mã]),
    cell-head([Đầu việc cá nhân]),
    cell-head([Sản phẩm/điều kiện nghiệm thu]),
    cell([L-01]),
    cell([Thiết kế firmware ESP32-CAM, Wi-Fi và giao diện camera/AI cục bộ]),
    cell([Camera--AI--microSD; website không chứa telemetry cảm biến]),
    cell([L-02]),
    cell([Tổ chức record, label map, audit split và notebook huấn luyện]),
    cell([Notebook tái lập; tập train, validation và held-out tách biệt]),
    cell([L-03]),
    cell([Huấn luyện, xuất INT8 và kiểm tra metadata/model hash]),
    cell([Gate float–INT8–field–OOD trước khi tích hợp]),
    cell([L-04]),
    cell([Tích hợp TFLM, tiền xử lý ảnh, nhãn Việt và trạng thái unknown]),
    cell([Firmware camera/AI; thông báo giới hạn suy luận]),
    cell([L-05]),
    cell([Tổ chức logger microSD và protocol xác nhận mẫu]),
    cell([JPEG, metadata, model hash và `human_label`]),
    cell([L-06]),
    cell([Chuẩn bị cây cà chua và kịch bản trình diễn thực tế]),
    cell([Ghi điều kiện chụp; chỉ đánh giá ảnh có nhãn người xác nhận]),
  ),
  [Đầu việc cá nhân của Lương Hải Long và sản phẩm nghiệm thu],
)

== Mục tiêu kỹ thuật

Mục tiêu không phải là tuyên bố một chẩn đoán bệnh học tự động. Hệ thống tạo tín hiệu sàng lọc trên ảnh, lưu mẫu khó để người kiểm tra xác nhận và đưa mẫu hợp lệ vào vòng cải thiện dữ liệu. Đây là điều kiện cần để tránh dùng nhãn do model tự tạo làm ground truth.

= THIẾT KẾ DỮ LIỆU VÀ MÔ HÌNH

== Tính độc lập của tập dữ liệu

Gọi $D_("tr")$, $D_("va")$ và $D_("te")$ lần lượt là train, validation và held-out. Một protocol tối thiểu yêu cầu các tập ảnh độc lập theo nội dung và theo định danh ảnh:

$
  D_("tr") inter D_("va") = D_("tr") inter D_("te") = D_("va") inter D_("te") = emptyset.
$ <eq:split>

Nếu hai ảnh giống nhau xuất hiện với nhãn khác nhau, record bị cách ly để kiểm tra thay vì ép nhận vào huấn luyện. Với ảnh field do ESP32-CAM thu, metadata phải lưu nguồn, thời điểm, hash và nhãn do người kiểm tra; giá trị dự đoán không được dùng thay nhãn thật. Cách phân chia này trực tiếp giảm rủi ro leakage giữa quá trình tối ưu và đánh giá. @hughes2015 @mohanty2016

#fig(
  framed-image("assets/dataset_inventory_from_export.png", height: 10.2cm),
  [Quy mô dữ liệu theo nguồn và partition được ghi trong artifact của notebook. Tỷ trọng PlantVillage lớn hơn các nguồn field-like, vì vậy không dùng accuracy gộp để đại diện cho điều kiện ESP32-CAM. Biểu đồ do tác giả dựng lại từ `dataset_inventory.csv`. @agriEyeExport2026],
)

== Provenance dữ liệu và notebook Kaggle

Các nguồn dữ liệu không được gộp thành một tên gọi chung là “tập ảnh cây”. Mỗi nguồn mang một miền ảnh và vai trò khác nhau trong notebook. Việc lưu provenance cho từng record cho phép giải thích vì sao metric trên PlantVillage sạch không thể thay cho hiệu năng của camera OV2640. Các URL trong bảng là nguồn mô tả dữ liệu; artifact đã xuất mới là căn cứ cho số lượng record và kết quả của lần chạy được báo cáo.

#tbl(
  standard-table(
    columns: (3.15cm, 5.05cm, 1fr),
    cell-head([Nguồn]),
    cell-head([Vai trò trong quy trình cá nhân]),
    cell-head([Kiểm soát bắt buộc]),
    cell([New Plant Diseases Dataset]),
    cell(
      [Miền ảnh sạch để xây dựng baseline và đối chiếu trong phase huấn luyện],
    ),
    cell([Không suy diễn trực tiếp ra hiện trường]),
    cell([PlantWild]),
    cell([Nguồn ảnh đa bối cảnh để nhận diện sai khác miền]),
    cell([Chuẩn hóa nhãn, kiểm tra duplicate]),
    cell([PlantDoc]),
    cell([Nguồn ảnh ngoài điều kiện studio, được audit trước khi ghép record]),
    cell([Cách ly xung đột nhãn]),
    cell([PlantSeg v2]),
    cell(
      [Nguồn có annotation vùng cây, được xem xét cho crop và đánh giá tính phù hợp của ảnh],
    ),
    cell([Không coi mask là nhãn bệnh]),
  ),
  [Nguồn dữ liệu, vai trò và ràng buộc diễn giải trong notebook của nhóm. @kagglePlantVillage @kagglePlantWild @kagglePlantDoc @kagglePlantSeg],
)

Notebook tái lập do cá nhân duy trì cùng nhóm nằm tại #link("https://www.kaggle.com/code/luonghailong/agrieye-esp32-plant-disease-tinyml")[Kaggle: AgriEye ESP32 Plant Disease TinyML]. Notebook lưu bước inventory, audit label, tách partition, huấn luyện theo pha, xuất model và các gate kiểm tra; không dùng nó để thay thế nội dung artifact đã khóa khi trích dẫn số liệu. @agriEyeKaggle2026

Một record $r_i$ của pipeline có thể biểu diễn bằng bộ thông tin

$
  r_i = (x_i, y_i, s_i, a_i, h_i),
$ <eq:record>

trong đó $x_i$ là đường dẫn ảnh, $y_i$ là nhãn đã audit, $s_i$ là nguồn/partition, $a_i$ là metadata augmentation và $h_i$ là hash nội dung. Nếu có hai record cùng $h_i$ nhưng khác $y_i$, chúng được đưa vào hàng đợi kiểm tra thay vì tự động đưa vào tập train. Quy tắc này tách rõ phát hiện dữ liệu lỗi khỏi việc “sửa” nhãn bằng phán đoán của model.

== Chuỗi tiền xử lý và suy luận

Với khung ảnh kích thước $W times H$, crop vuông trung tâm có cạnh $S=min(W, H)$ và gốc crop là

#ai-pipeline()

$ (x_0,y_0) = (frac(W-S, 2),frac(H-S, 2)). $ <eq:crop>

Tọa độ sau resize về tensor có kích thước $W_t times H_t$ được ánh xạ theo

$
  u_t = (u-x_0) dot frac(W_t, S), quad v_t = (v-y_0) dot frac(H_t, S).
$ <eq:resize>

Với scale $s$ và zero-point $z$, lượng tử hóa affine INT8 được mô tả bằng

$
  q = "clip"_(-128,127)("round"(frac(r, s))+z), quad r approx s dot (q-z).
$ <eq:int8>

Trong đó $r$ là giá trị thực của tensor và $q$ là mã INT8. TensorFlow Lite for Microcontrollers phù hợp với bộ nhớ hạn chế của vi điều khiển, nhưng lựa chọn model vẫn phải được ràng buộc bởi flash, tensor arena và tập toán tử hỗ trợ. @tflmesp32 @khan2023edge

#pagebreak(weak: true)
#pseudocode([Mã giả 1 — Luồng suy luận có kiểm soát], [
  1. Thu JPEG từ camera; kiểm tra chất lượng sáng, tương phản và biên ảnh. #linebreak()
  2. Nếu ảnh không đạt ngưỡng: ghi metadata với trạng thái `quality_reject`; kết thúc. #linebreak()
  3. Crop vuông trung tâm, resize về kích thước input và lượng tử hóa INT8. #linebreak()
  4. Gọi runtime TFLM; lấy hai xác suất lớn nhất $p_(1)$ và $p_(2)$. #linebreak()
  5. Tính $c=p_(1)$ và $m=p_(1)-p_(2)$; áp ngưỡng chấp nhận. #linebreak()
  6. Lưu JPEG/metadata của mẫu không chắc chắn; chờ xác nhận `human_label`.
])

Với xác suất lớp $p_k(x)$, nhãn dự đoán và margin được xác định bởi

$
  hat(y) = "arg max"_k p_k(x), quad c = "max"_k p_k(x), quad m = p_(1)-p_(2).
$ <eq:decision>

Chỉ khi đồng thời $c >= tau_c$ và $m >= tau_m$ thì model mới đưa ra nhãn sàng lọc; các trường hợp còn lại hiển thị `unknown/review required`. Ngưỡng $tau_c$ và $tau_m$ phải hiệu chỉnh bằng validation không rò rỉ, không chọn theo một ảnh trình diễn.

#fig(
  framed-image("assets/Screenshot 2026-08-20 020745.png", height: 8.6cm),
  [Giao diện camera/AI của nguyên mẫu. Ảnh ghi nhận giao diện phần mềm, không phải bằng chứng về độ chính xác trên hiện trường. Nguồn: nhóm thực hiện.],
)

#pagebreak()
== Huấn luyện đa miền và cổng phát hành

Notebook do cá nhân phụ trách lưu inventory dữ liệu, label audit, lịch sử học, candidate metrics, metadata lượng tử hóa và kết quả unknown-rejection. Checkpoint không được chọn dựa vào một chỉ số ảnh sạch. Thứ tự kiểm tra là clean, OV2640-stress, field-combined, float–INT8 và held-out; tập held-out không được dùng để điều chỉnh pha fine-tuning hay ngưỡng chấp nhận. Các nguồn New Plant Diseases Dataset, PlantWild, PlantDoc và PlantSeg được giữ nguyên provenance trong artifact để phân biệt miền ảnh sạch, ảnh ngoài đồng ruộng và ảnh có annotation. @kagglePlantVillage @kagglePlantWild @kagglePlantDoc @kagglePlantSeg @agriEyeExport2026

Notebook tái lập do nhóm công bố nằm tại #link("https://www.kaggle.com/code/luonghailong/agrieye-esp32-plant-disease-tinyml")[Kaggle: AgriEye ESP32 Plant Disease TinyML]. Liên kết cung cấp đường dẫn kiểm tra quy trình; phần số liệu của báo cáo cá nhân vẫn chỉ sử dụng artifact xuất được lưu cùng lần chạy. @agriEyeKaggle2026

#pseudocode([Mã giả 2 — Build model và kiểm định trước tích hợp], [
  1. Lập inventory, chuẩn hóa nhãn; cách ly duplicate hoặc ảnh có xung đột nhãn. #linebreak()
  2. Khóa train/validation/held-out theo record độc lập; lưu seed và cấu hình augmentation. #linebreak()
  3. Fine-tune theo pha; ghi loss và macro metrics sau mỗi epoch. #linebreak()
  4. So sánh candidate trên clean, OV2640-stress và field; không dùng held-out để chọn pha. #linebreak()
  5. Xuất INT8, xác minh tensor metadata, đánh giá float–INT8 và unknown-rejection. #linebreak()
  6. Chỉ tích hợp khi cổng field, lượng tử hóa và unknown-rejection đều đạt; nếu không gắn `REVIEW_REQUIRED`.
])

Khoảng suy giảm từ ảnh sạch sang ảnh stress và sai khác sau lượng tử hóa được theo dõi bằng

$
  Delta_A = A_("clean") - A_("stress"), quad
  Delta_("INT8") = F_1("INT8") - F_1("float").
$ <eq:domain-gap-personal>

Một $Delta_A$ lớn cho biết đặc trưng học được chưa bền vững trước nén JPEG, blur, phơi sáng và góc chụp của OV2640. Ngược lại, $Delta_("INT8")$ nhỏ chỉ chứng tỏ định dạng INT8 ít làm giảm metric trên partition đang xét; nó không đủ để chứng minh model dùng được ngoài hiện trường.

#fig(
  framed-image("assets/candidate_metrics_from_export.png", height: 10.2cm),
  [So sánh các checkpoint trong artifact theo clean accuracy, OV2640-stress accuracy và field macro-F1. Pha full-backbone-adapted được artifact chọn, nhưng field macro-F1 vẫn thấp nên không được diễn giải như khả năng chẩn đoán triển khai. Biểu đồ do tác giả dựng lại từ `candidate_metrics.csv`. @agriEyeExport2026],
)

#fig(
  framed-image("assets/training_history_from_export.png", height: 10.2cm),
  [Lịch sử accuracy và loss theo các pha tối ưu của notebook. Đồ thị hỗ trợ truy vết diễn biến học; việc dừng epoch và chọn checkpoint vẫn phải dựa trên validation khóa trước cùng các cổng đa miền. Biểu đồ do tác giả dựng lại từ `training_history.csv`. @agriEyeExport2026],
)

#tbl(
  standard-table(
    columns: (3.85cm, 2.1cm, 2.1cm, 1fr),
    cell-head([Partition / định dạng]),
    cell-head([Accuracy]),
    cell-head([Macro-F1]),
    cell-head([Kết luận đúng phạm vi]),
    cell([PlantVillage clean, float]),
    cell([0,916]),
    cell([0,915]),
    cell([Ảnh sạch; không đại diện field]),
    cell([OV2640 stress, float]),
    cell([0,447]),
    cell([0,435]),
    cell([Suy giảm miền đáng kể]),
    cell([Field-combined, float]),
    cell([0,135]),
    cell([0,119]),
    cell([Không đạt cổng phát hành]),
    cell([Field subset, INT8]),
    cell([0,136]),
    cell([0,122]),
    cell([INT8 không khắc phục sai khác miền]),
    cell([Held-out, INT8]),
    cell([0,164]),
    cell([0,139]),
    cell([Đánh giá độc lập khóa cuối]),
  ),
  [Bảng metrics ghi trong artifact huấn luyện; trạng thái phát hành là `REVIEW_REQUIRED`. @agriEyeExport2026],
)

Artifact được chọn báo cáo AUROC unknown-rejection held-out $0.516$, nên cổng unknown-rejection không đạt. Hệ thống vì vậy phải ưu tiên hiển thị `unknown/review required`, lưu ảnh khó và thu thập thêm dữ liệu ESP32-CAM có nhãn người kiểm tra thay vì ép gán tên bệnh. Đây là giới hạn được cá nhân ghi nhận khi bàn giao model cho firmware. @agriEyeExport2026

#tbl(
  standard-table(
    columns: (3.0cm, 4.0cm, 1fr),
    cell-head([Biến dạng mô phỏng]),
    cell-head([Mục đích trong notebook]),
    cell-head([Giới hạn diễn giải]),
    cell([Mờ và giảm độ tương phản]),
    cell([Mô phỏng mất chi tiết biên lá khi OV2640 mất nét hoặc ánh sáng yếu]),
    cell([Không thay thế ảnh ESP32-CAM có nhãn]),
    cell([Nén JPEG]),
    cell([Kiểm tra độ nhạy với blocking và sai lệch màu do ảnh nén]),
    cell([Không đo tốc độ hoặc chất lượng camera thật]),
    cell([Phơi sáng, màu và thay đổi kích thước]),
    cell([Tạo stress có kiểm soát cho pipeline crop–resize–INT8]),
    cell([Không là phép đo hiện trường]),
  ),
  [Các biến dạng ảnh được cấu hình trong notebook để stress-test theo đặc trưng OV2640. Mỗi phép biến dạng được mô tả độc lập và không được dùng để suy ra accuracy thực địa. @agriEyeExport2026],
)

#fig(
  framed-image("assets/model_crop_confusion_matrix.png", height: 10.8cm),
  [Ma trận nhầm lẫn mức crop của candidate đã xuất. Ma trận phải được xem cùng macro-F1 đa miền; các ô chéo tốt ở crop không phủ nhận field-combined macro-F1 thấp. Nguồn: output notebook do tác giả phát triển. @agriEyeExport2026],
)

== Tiêu chí đánh giá model

Với lớp quan tâm, precision, recall và $F_1$ được báo cáo bằng

$
  "precision" = frac("TP", "TP"+"FP"), quad "recall" = frac("TP", "TP"+"FN"),
$ <eq:precision>

$ F_1 = 2 dot frac("precision" dot "recall", "precision"+"recall"). $ <eq:f1>

Loss đa lớp cho nhãn one-hot $y_k$ và xác suất $p_k$ là

$ cal(L) = -sum_(k=1)^K y_k log p_k. $ <eq:loss>

Epoch được chọn theo validation loss thay vì đẩy số epoch cực đại: $e^* = "arg min"_e cal(L)_("va")(e)$. Khi $cal(L)_("va")$ không cải thiện trong cửa sổ patience định trước, huấn luyện dừng để giảm overfit. Các metric này phải được tính thêm trên held-out và ảnh field có nhãn người xác nhận trước khi được trích dẫn là hiệu năng hệ thống. @mohanty2016 @khan2023edge

Đối với dữ liệu nhiều lớp, báo cáo không nên che mất lớp yếu bằng accuracy gộp. Giá trị macro trung bình được tính theo

$
  F_(1,"macro") = frac(1, C) sum_(k=1)^C F_(1,k),
$ <eq:macro-f1>

trong đó mỗi $F_(1,k)$ được tính riêng cho lớp $k$. Confusion matrix và số lượng ảnh của từng lớp cần đi cùng $F_(1,"macro")$ để người đọc nhận ra trường hợp một lớp có nhiều mẫu đã chi phối kết quả chung. Với ảnh ngoài miền hoặc ảnh suy giảm, báo cáo thêm tỉ lệ bị từ chối $r_"reject"$; không được xem tỉ lệ từ chối cao là một cải thiện nếu nó làm hệ thống hầu như không trả về nhãn.

Chênh lệch sau lượng tử hóa được đánh giá trực tiếp trên cùng tập khóa bằng

$
  Delta F_1 = F_(1,"INT8") - F_(1,"float"),
$ <eq:quant-gap>

và chỉ artifact có $Delta F_1$ nằm trong sai số chấp nhận trước đã định nghĩa mới được xét để nạp vào ESP32-CAM. Để chống chọn ngưỡng theo kết quả, bộ ngưỡng $(tau_c,tau_m)$ phải khóa trước khi mở tập kiểm tra cuối; mọi điều chỉnh sau đó được ghi thành một lượt thực nghiệm mới.

Nhờ cách đánh giá này, số epoch, kiến trúc và định dạng xuất model trở thành các tham số có thể kiểm chứng, thay vì các lựa chọn mô tả cảm tính. Phần bằng chứng cần nêu rõ bộ dữ liệu, phép chia dữ liệu, seed, số lượt lặp và ngày xuất artifact; khi thiếu một trong các trường đó, kết quả chỉ nên xem là bản thử nghiệm nội bộ.

= TÍCH HỢP FIRMWARE VÀ VÒNG DỮ LIỆU

== Tích hợp tại ESP32-CAM

Firmware tách camera, inference, web camera/AI và SD logger thành các ranh giới có thể kiểm tra. Giao diện web chỉ giữ stream camera, trạng thái AI và tên nhãn; telemetry cảm biến không được đưa vào ESP32-CAM để tránh tăng tải bộ nhớ và tranh chấp với JPEG/Wi-Fi. Lúc nạp, GPIO0 chỉ nối GND để vào bootloader; sau khi nạp phải tháo cầu và reset.

== Wi-Fi, HTTP cục bộ và cơ chế tránh lag camera

Thiết bị ưu tiên kết nối Wi-Fi ở chế độ station. Khi không có cấu hình hoặc quá thời gian chờ kết nối, firmware chuyển sang access point riêng và in địa chỉ IP để người dùng mở từ thiết bị cùng mạng. Vì vậy, địa chỉ truy cập đúng là `http://<IP-ESP32-CAM>/`; từ “localhost” chỉ đúng trên chính thiết bị đang chạy trình duyệt và không thay thế được địa chỉ IP của ESP32-CAM.

Một HTTP server ở cổng 80 trả trang điều khiển và API suy luận. Luồng MJPEG được tách sang cổng 81, còn đường dẫn `/stream` tại cổng 80 chỉ chuyển hướng sang nguồn MJPEG. Về tải, inference không chạy liên tục theo từng frame: nút trên giao diện mới gửi yêu cầu `POST /api/infer` để lấy một frame, tiền xử lý và chạy TFLM. Đồng thời, camera được bảo vệ bằng mutex; task MJPEG chỉ sao chép frame dưới khóa rồi truyền phần dữ liệu đã sao chép. Thiết kế này tránh để stream và inference cùng giữ frame buffer camera trong một thời điểm, nhưng không thay thế phép đo latency trên bo mạch.

#tbl(
  standard-table(
    columns: (3.15cm, 3.65cm, 1fr),
    cell-head([Giao diện]),
    cell-head([Hành vi firmware đã đối chiếu]),
    cell-head([Ý nghĩa vận hành]),
    cell([`GET /` - cổng 80]),
    cell([Trả giao diện HTML tĩnh, đặt `Cache-Control: no-store`]),
    cell([Mở bằng IP nội bộ từ máy/điện thoại cùng Wi-Fi]),
    cell([`GET /stream` - cổng 80]),
    cell([Trả redirect 302 đến MJPEG ở cổng 81]),
    cell([Tách server điều khiển khỏi server frame]),
    cell([`GET /stream` - cổng 81]),
    cell([Trả `multipart/x-mixed-replace` JPEG, chu kỳ mục tiêu 125 ms]),
    cell([Mục tiêu tối đa xấp xỉ 8 FPS; cần đo thực tế]),
    cell([`POST /api/infer`]),
    cell([Thu một frame, tiền xử lý và trả JSON nhãn/trạng thái]),
    cell([Suy luận theo yêu cầu để ưu tiên live camera]),
  ),
  [Biên giao tiếp web camera/AI được đối chiếu từ firmware ESP32-CAM của nhóm. Không có endpoint telemetry cảm biến trong cấu hình camera hiện hành. Nguồn: nhóm thực hiện.],
)

#pseudocode([Mã giả 3 - Phục vụ camera/AI qua Wi-Fi], [
  1. Khởi tạo camera, model INT8, logger microSD và kết nối Wi-Fi station. #linebreak()
  2. Nếu station không kết nối được trong thời gian chờ: mở access point; công bố IP cục bộ. #linebreak()
  3. Khi nhận `GET /`: trả trang điều khiển không cache. #linebreak()
  4. Khi task MJPEG nhận client: lấy camera mutex, sao chép JPEG, trả frame rồi nhả mutex. #linebreak()
  5. Khi nhận `POST /api/infer`: lấy một frame, crop/resize/INT8, gọi TFLM và trả JSON. #linebreak()
  6. Với mẫu không chắc chắn: ghi JPEG và metadata; chờ `human_label`, không tự tái huấn luyện.
])

Nếu $T_f$ là thời gian tạo và truyền một frame, chu kỳ stream do firmware đặt là

$
  T_{"stream,nom"} = max(T_f, 125 " ms"), quad
  f_{"nom,max"} = frac(1000 " ms/s", 125 " ms") = 8 " frame/s".
$ <eq:stream-target>

Đây là giới hạn mục tiêu từ cấu hình, không phải FPS đã đo. Với một lần người dùng yêu cầu inference, độ trễ tổng cần được ghi riêng theo

$
  t_{"request"} = t_{"wait-lock"} + t_{"capture"} + t_{"preprocess"}
  + t_{"invoke"} + t_{"json"} + t_{"network"}.
$ <eq:http-latency>

Phép phân rã này giúp xác định điểm nghẽn thay vì kết luận cảm tính rằng lag do model hay Wi-Fi. Lần nghiệm thu sau cần log tối thiểu $p_(50)$ và $p_(95)$ của từng hạng tử trên cùng cấu hình nguồn cấp, thẻ nhớ và môi trường mạng.

#fig(
  framed-image("assets/phone_web_20260820_234617.jpg", height: 12.6cm),
  [Giao diện AgriEye được mở từ điện thoại tại địa chỉ nội bộ `http://192.168.4.1/` khi ESP32-CAM chạy access point. Ảnh xác nhận đường truy cập Wi-Fi và luồng giao diện camera/AI; nhãn hiển thị trong một lượt suy luận không phải ground truth, không chứng minh accuracy hiện trường hay một kết luận chẩn đoán. Nguồn: nhóm chụp ngày 20/08/2026.],
)

== Minh chứng tích hợp và thu ảnh

#fig(
  framed-image("assets/camera_bench_20260820_102423.jpg", height: 10.6cm),
  [Thiết lập bench camera: ESP32-CAM quan sát ảnh tham chiếu hiển thị trên màn hình. Hình xác nhận hướng camera và đối tượng thử; không phải đánh giá field, cũng không chứng minh model nhận diện đúng. Nguồn: nhóm chụp ngày 20/08/2026.],
)

#fig(
  framed-image("assets/Screenshot 2026-08-20 021138.png", height: 8.6cm),
  [Trạng thái `unknown/review required` khi không đủ điều kiện chấp nhận nhãn. Nguồn: nhóm thực hiện.],
)

== Logger microSD và truy vết mẫu

Logger dùng thẻ FAT32 để giữ JPEG cùng record inference. Nếu thẻ không mount được, camera và AI vẫn chạy; lỗi được ghi log. Mỗi record cần có sequence, timestamp, confidence, margin, thông số chất lượng ảnh, phiên bản firmware, hash model và trường `human_label` ban đầu rỗng. Đây là cơ chế thu thập có trách nhiệm: chỉ record có nhãn người xác nhận mới được xét làm dữ liệu phát triển tiếp theo.

Với nội dung ảnh $I$, checksum lưu kèm record có thể biểu diễn là

$ h_I = "SHA-256"(I). $ <eq:hash>

Khi đọc lại, tính toàn vẹn được kiểm tra bằng điều kiện $tilde(h)_I = h_I$. Mục đích là phát hiện thay đổi tệp; checksum không xác nhận chất lượng nhãn hay tính đại diện của dữ liệu.

#fig(
  framed-image-cover("assets/microSD_32gb_20260820_233939.jpg", 10.8cm),
  [Thẻ microSD SanDisk Ultra dung lượng danh định 32 GB được chuẩn bị cho logger ảnh của ESP32-CAM. Ảnh là bằng chứng phần cứng; định dạng FAT32, trạng thái mount, tốc độ ghi và độ bền thẻ phải được xác nhận bằng log nghiệm thu riêng. Nguồn: nhóm chụp ngày 20/08/2026.],
)

= MINH CHỨNG, GIỚI HẠN VÀ KẾ HOẠCH

== Minh chứng có thể kiểm tra

#tbl(
  standard-table(
    columns: (3.2cm, 1fr, 4.6cm),
    cell-head([Artifact]),
    cell-head([Xác nhận được]),
    cell-head([Không được suy diễn]),
    cell([Notebook dữ liệu/model]),
    cell([Quy trình chuẩn bị dữ liệu, export model và gate]),
    cell([Accuracy field nếu chưa có tập field được xác nhận]),
    cell([Firmware ESP32-CAM]),
    cell([Camera, UI AI tối giản, logger microSD và nhánh unknown]),
    cell([FPS, $p_(50)$/$p_(95)$ inference, heap cực tiểu nếu chưa đo trên bo]),
    cell([Website Wi-Fi cục bộ]),
    cell([Station/AP, trang camera, MJPEG và API suy luận theo yêu cầu]),
    cell([Thông lượng mạng và độ trễ nếu chưa đo trên bo]),
    cell([Record microSD]),
    cell([Cấu trúc JPEG + metadata + human_label]),
    cell([Tính đúng của nhãn trước khi có kiểm tra của người]),
  ),
  [Phạm vi diễn giải của artifact thuộc phần việc cá nhân],
)

== Kế hoạch nghiệm thu cá nhân

Ba phép thử bắt buộc trước khi chốt model là: (i) kiểm tra split và duplicate theo hash; (ii) so sánh float với INT8 trên cùng held-out; (iii) đánh giá ảnh ESP32-CAM thực tế có nhãn người kiểm tra. Đối với runtime, cần đo thời gian capture, tiền xử lý và invoke riêng rẽ; tổng độ trễ là

$
  t_"total" = t_"capture" + t_"preprocess" + t_"invoke" + t_"post".
$ <eq:latency>

Trình bày $p_(50)$, $p_(95)$, FPS và số ảnh rejected/unknown sẽ đáng tin hơn một giá trị trung bình duy nhất. Khi gate chưa đạt, thay đổi cần ưu tiên là ánh sáng, khoảng cách chụp, vùng lá trong khung và dữ liệu field có nhãn; không kết luận rằng chỉ cần tăng độ lớn model là giải quyết được sai khác miền ảnh.

#pagebreak()
#unnumbered-chapter([TÀI LIỆU THAM KHẢO])
#set text(size: 13pt)
#set par(leading: 0.50em, first-line-indent: 0pt)
#bibliography("references.bib", style: "ieee", title: none, full: true)
