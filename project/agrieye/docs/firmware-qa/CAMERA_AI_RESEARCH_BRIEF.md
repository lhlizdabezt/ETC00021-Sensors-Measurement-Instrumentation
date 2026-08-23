# Research brief: giảm nhận dạng sai trên ESP32-CAM OV2640

**Ngày tra cứu và cập nhật:** 2026-08-19  
**Phạm vi:** classifier 38 lớp, input INT8 96 × 96, suy luận cục bộ trên ESP32-CAM AI-Thinker

## Kết luận kỹ thuật

Camera 2 MP không phải nút thắt duy nhất. Firmware cuối cùng vẫn nén mọi ảnh về tensor 96 × 96, nên tăng ảnh chụp từ VGA lên UXGA không làm tensor có thêm 17 lần thông tin hữu ích. Nhận dạng sai hiện tại chủ yếu do ba yếu tố kết hợp:

1. lens OV2640 lệch focus hoặc ánh sáng không ổn định làm mất triệu chứng trước khi resize;
2. classifier học ảnh PlantVillage nền sạch nhưng phải suy luận trên ảnh field có nền, bóng, che khuất và tỷ lệ lá khác;
3. taxonomy của PlantVillage, PlantWild và PlantDoc không tương đương hoàn toàn.

V6 xác nhận chẩn đoán này: 95,50% trên PlantVillage nhưng chỉ 9,56% trên field test INT8. Ver8 đạt 91,60% clean nhưng chỉ 16,41% field held-out INT8; OOD AUROC held-out 0,5164 và crop confusion 0,6910. Sai lệch float → INT8 chỉ khoảng 0,10 điểm phần trăm. Do đó thứ tự tối ưu là **quang học → dữ liệu/label → model → INT8**, không phải super-resolution trên ESP32.

## Phương án triển khai

| Tầng | Thay đổi | Lý do |
|---|---|---|
| Quang học | Lau lens, xoay vòng lens để chỉnh nét ở đúng khoảng cách trình diễn, dùng ánh sáng tán đều, lá phủ 60–85% khung vuông | Focus sai làm mất chi tiết bệnh không thể phục hồi bằng model |
| Capture | JPEG VGA 640 × 480, quality 10, PSRAM, lấy frame mới nhất; bỏ một frame cũ trước inference | Espressif khuyến nghị JPEG khi dùng PSRAM/Wi-Fi; số quality nhỏ hơn cho JPEG chất lượng cao hơn |
| Gate ảnh | Từ chối frame cháy sáng, quá tối, thiếu tương phản hoặc quá mờ trước inference | Giảm false positive do đầu vào hỏng mà không làm model nặng hơn |
| Dữ liệu | PlantVillage chống quên; PlantWild/PlantDoc/PlantSeg làm miền field; ảnh đúng ESP32-CAM làm miền đích | Khớp phân phối triển khai quan trọng hơn tăng số ảnh nền sạch |
| Huấn luyện | Augmentation mạnh chỉ cho PlantVillage; augmentation nhẹ cho field; field-first sampling; crop-aware loss; fine-tune ba pha | V6 đã phá thêm chi tiết của ảnh field và chưa mở đủ backbone |
| Open set | Giữ hard negative và confidence/margin rejection | Không ép tay, đất, nền hoặc bệnh ngoài taxonomy vào một trong 38 lớp |
| Active learning | microSD lưu ca khó; người dùng xác nhận `human_label`; fine-tune theo session | Tạo dữ liệu đúng OV2640 với ít công thu và không tự khuếch đại nhãn sai |

Tài liệu driver chính thức của Espressif cho biết OV2640 hỗ trợ tối đa 1600 × 1200, nhưng với ESP32, JPEG là lựa chọn thực tế khi dùng độ phân giải cao và Wi-Fi; RGB/YUV gây tải lớn lên PSRAM. Firmware dùng JPEG VGA rồi giải mã về RGB, đúng hướng dẫn này: [Espressif esp32-camera](https://github.com/espressif/esp32-camera).

## Dataset và notebook nên dùng

### 1. PlantDoc — ưu tiên cho classification field

Repo chính thức chứa Cropped PlantDoc dùng cho classification, gồm ảnh ngoài điều kiện phòng lab và giấy phép CC BY 4.0: [PlantDoc-Dataset](https://github.com/pratikkayal/PlantDoc-Dataset). Paper gốc có 2.598 ảnh, 13 loài và tới 17 nhóm bệnh; tác giả báo dữ liệu này có thể cải thiện accuracy tới 31 điểm phần trăm so với mô hình không được thích nghi field.

PlantDoc phù hợp để fine-tune, nhưng ảnh crop thường nhỏ. Notebook không áp blur/nén mạnh lần hai và giữ `train/valid/test` riêng.

### 2. PlantWild / PlantWild v2 — ưu tiên cho stress-test và field diversity

Trang dự án cung cấp PlantWild, PlantWild v2 và baseline chính thức: [PlantWild](https://tqwei05.github.io/PlantWild/) và [MVPDR](https://github.com/tqwei05/MVPDR). PlantWild gốc có 89 lớp; v2 có 115 lớp và đã được chuyên gia rà lại. Đây là nguồn tốt để học nền, góc nhìn và biểu hiện bệnh ngoài thực địa.

Baseline MVPDR dùng CLIP và nhiều prototype, phù hợp làm **teacher/offline benchmark trên Kaggle**, không phù hợp nhúng trực tiếp vào ESP32-CAM. Có thể dùng teacher để rà nhãn hoặc distillation ở vòng sau, nhưng model triển khai vẫn phải là CNN INT8 nhỏ.

### 3. PlantSeg v2 — bổ sung giám sát vùng bệnh khi huấn luyện

[PlantSeg](https://github.com/tqwei05/PlantSeg) cung cấp ảnh in-the-wild, mask vùng bệnh, metadata và split chính thức. Bản công bố trên *Scientific Data* mô tả 7.774 ảnh bệnh thuộc 115 tổ hợp cây–bệnh; mask được giám sát bởi chuyên gia và dữ liệu phát hành theo CC BY-NC 4.0 ([DOI 10.1038/s41597-025-06513-4](https://doi.org/10.1038/s41597-025-06513-4)).

Notebook V10.1 đọc `coco_annotations.json` và `Metadatav2.csv`, đối chiếu nhãn từ COCO, metadata và tên ảnh, đồng thời giữ split 70/10/20 chính thức. Bounding box COCO được ưu tiên; mask chỉ là fallback. ROI có padding được tạo **sau khi chia split** và chỉ bổ sung vào train. Validation/test luôn dùng ảnh đầy đủ, nên không có lợi thế đánh giá do biết trước vùng bệnh. Segmentation model không được đưa lên ESP32-CAM.

### 4. PlantVillage — chỉ làm miền sạch

[PlantVillage-Dataset](https://github.com/spMohanty/PlantVillage-Dataset) giữ đủ taxonomy 38 lớp và giúp chống quên. Không dùng accuracy nội bộ của PlantVillage để tuyên bố hiệu năng ngoài hiện trường.

### 5. Dữ liệu microSD của đúng ESP32-CAM — miền đích ưu tiên

Firmware 2.9.0 lưu ca quality-reject, confidence thấp và mẫu thưa của ca accepted vào `/agrieye`. Notebook V10.1 chỉ nhận hàng có `human_label` do người kiểm tra điền; `label` dự đoán không bao giờ được dùng làm ground truth. Toàn bộ ảnh cùng `session` mang chung group key để giảm leakage giữa train, validation và test.

Đây là active-learning loop có giá trị hơn việc tăng hàng triệu ảnh nền sạch: model tự chỉ ra vùng bất định, nhưng quyết định nhãn vẫn thuộc con người. Bộ đầu tiên nên ưu tiên cặp cây/bệnh đang confusion cao, nhiều khoảng cách, ánh sáng và nền giống buổi trình diễn. Mỗi lớp cần tối thiểu một số phiên độc lập; không chụp burst duy nhất rồi chia ngẫu nhiên từng ảnh.

Logger dùng `SD_MMC.begin("/sdcard", true)` theo chế độ 1-bit của Arduino-ESP32. Tài liệu Espressif xác nhận SD_MMC là API phần cứng của ESP32/ESP32-S3 và không cần cài module thư viện Arduino khác: [Arduino-ESP32 SD_MMC](https://github.com/espressif/arduino-esp32/blob/master/libraries/SD_MMC/README.md).

### 6. Notebook/firmware ESP32-CAM tham khảo

- [Edge Impulse image classification tutorial](https://docs.edgeimpulse.com/tutorials/end-to-end/image-classification): quy trình thu dữ liệu cân bằng, transfer learning và triển khai C++ lên thiết bị nhúng.
- [alankrantas ESP32-CAM image classification](https://github.com/alankrantas/edge-impulse-esp32-cam-image-classification): ví dụ live classification và lưu ý phải có lớp/logic “không thuộc đối tượng”.

Rà soát GitHub ngày 2026-08-19 cho thấy nhiều dự án ghi “ESP32-CAM plant disease” nhưng thực tế ESP32 chỉ phát MJPEG, còn Flask/YOLO/PyTorch chạy trên PC. Chúng hữu ích để tham khảo thu ảnh nhưng không phải bằng chứng rằng model đã được nhúng vào ESP32. Chỉ các pipeline có `.tflite` full-INT8, TFLite Micro và đo tài nguyên trên bo mới cùng lớp triển khai với AgriEye.

Nghiên cứu CVPR Workshops 2025 của Shinde đánh giá đồng thời resolution 128×128, 64×64, 32×32, quantization và pruning; kết quả xác nhận low-resolution training phải là một biến thí nghiệm có đo trade-off, không phải chỉ resize lúc triển khai. Tuy nhiên thí nghiệm dùng PlantVillage nền sạch, nên không thay thế PlantWild/PlantSeg hoặc dữ liệu SD đúng OV2640: [CVPR Open Access](https://openaccess.thecvf.com/content/CVPR2025W/V4A/html/Shinde_An_Efficient_and_Scalable_Framework_for_Lightweight_Crop_Disease_Recognition_CVPRW_2025_paper.html).

Notebook phát hành của dự án là `training/AgriEye_OV2640_38Class_Field_Adapt_INT8.ipynb`. Đây là source V10.1 MAXGPU-SD-FP32REF; Ver8, Ver9 và Ver10 chỉ được ghi trong `MODEL_V8_V9_V10_VALIDATION.md`, không dùng làm firmware.

## Thiết kế thí nghiệm V10.1

1. Audit COCO/metadata, mapping và deduplicate xuyên mọi miền trước huấn luyện; hard-negative train không lấy từ validation.
2. Chạy toàn bộ augmentation trong FP32 ngay cả khi backbone dùng `mixed_float16`; smoke test dtype/NaN là cổng bắt buộc.
3. Dùng PlantVillage mild/camera augmentation để chống quên; PlantWild và PlantSeg là hai miền field chính; SD đã xác nhận là miền đích ưu tiên.
4. PlantDoc chỉ giữ box lớn nhất/ảnh/lớp và có trọng số thấp hơn do ảnh crop nhỏ; PlantSeg lesion ROI chiếm khoảng 10% luồng, chỉ trong train.
5. Dùng augmentation field bảo toàn triệu chứng: biến đổi hình học nhỏ, JPEG 55–94, blur xác suất thấp.
6. Thêm crop-aware auxiliary loss từ 38 class probability sang 14 loại cây; graph triển khai vẫn chỉ có output 38 lớp.
7. Kiểm fingerprint source bằng model tham chiếu FP32; kiểm riêng sai khác compute policy của model mixed-FP16 trước khi fine-tune head, các block trên rồi toàn backbone.
8. Chọn checkpoint **ngay trong từng pha** theo 75% field macro-F1, 15% stress và 10% clean; không dùng `val_loss` làm đại diện cho mục tiêu triển khai.
9. Hiệu chuẩn UNKNOWN trên validation, sau đó xác nhận lại precision/coverage/rejection/AUROC bằng unknown held-out test.
10. Chỉ tạo `agri_eye_cam38_multidomain_esp32_export.zip` nếu float field, INT8 và unknown-rejection cùng đạt. Nếu không, tên gói là `review_required.zip`.

### Cấu hình MAXGPU có kiểm soát

- `MirroredStrategy` tạo một replica đồng bộ cho mỗi GPU và batch toàn cục tăng theo số replica. Đây là cơ chế multi-GPU một máy được TensorFlow hỗ trợ trực tiếp với `Model.fit`.
- `mixed_float16` chỉ bật khi mọi GPU có compute capability ≥ 7.0; P100/CPU giữ `float32`. Lớp softmax cuối và pipeline ảnh luôn FP32. Batch mỗi replica là 256 và được nhân theo số GPU.
- XLA, `steps_per_execution=128`, `map(..., num_parallel_calls=AUTOTUNE)` và `prefetch(AUTOTUNE)` giảm overhead Python và chồng lấp nạp ảnh với huấn luyện.
- Mỗi epoch lấy 192.000 mẫu. Trần epoch là 200 (24 head, 96 upper blocks, 80 full backbone), nhưng callback chỉ lưu khi composite field score tăng và dừng sớm sau nhiều lần đánh giá không cải thiện. Tăng epoch không được phép thay thế đo generalization.
- AdamW dùng warm-up tuyến tính rồi cosine decay. Mọi cấu hình runtime, peak learning rate và checkpoint audit được xuất vào artifact để thí nghiệm có thể truy vết.

Các lựa chọn tăng tốc bám theo hướng dẫn chính thức: [TensorFlow mixed precision](https://www.tensorflow.org/guide/mixed_precision), [distributed training](https://www.tensorflow.org/guide/distributed_training), [tf.data performance](https://www.tensorflow.org/guide/data_performance) và [GPU performance analysis](https://www.tensorflow.org/guide/gpu_performance_analysis). Mixed precision/XLA là tối ưu throughput huấn luyện; chúng không làm mô hình trên ESP32 lớn hơn vì artifact cuối vẫn full-INT8 96 × 96.

## Giới hạn

Không tìm thấy public dataset có ground-truth bệnh cây được chụp có hệ thống bằng đúng ESP32-CAM AI-Thinker/OV2640 và khớp taxonomy 38 lớp. Public dataset giảm đáng kể công tự thu, nhưng không thay hoàn toàn ảnh từ đúng camera. SD Logger V3.2 là cách ít tốn công nhất để tạo calibration set nhỏ, tập trung vào các cặp confusion cao và điều kiện trình diễn thật.

Không chạy super-resolution trên ESP32: nó tăng RAM/latency nhưng không tạo lại chi tiết đã mất do out-of-focus. Nghiên cứu low-resolution dùng ESRGAN cho thấy SR có thể giúp trong pipeline GPU/PC, nhưng mô hình SR đó không phù hợp tài nguyên ESP32 và không phải bằng chứng cho ảnh out-of-focus. Nếu được nâng phần cứng, ESP32-S3 + camera có autofocus là hướng nâng cấp có ý nghĩa hơn; với bo hiện tại, chỉnh focus cơ học và model field-first có hiệu quả/rủi ro tốt hơn.

## Tài liệu gốc

- Espressif Systems. *ESP32 Camera Driver*. https://github.com/espressif/esp32-camera
- Espressif Systems. *Arduino-ESP32 SD_MMC*. https://github.com/espressif/arduino-esp32/blob/master/libraries/SD_MMC/README.md
- Singh, D., et al. (2020). *PlantDoc: A Dataset for Visual Plant Disease Detection*. https://doi.org/10.1145/3371158.3371196
- Wei, T., et al. (2024). *Benchmarking In-the-Wild Multimodal Plant Disease Recognition and A Versatile Baseline*. https://doi.org/10.1145/3664647.3680599
- Wei, T., et al. (2026). *A Large-Scale In-the-wild Dataset for Plant Disease Segmentation*. https://doi.org/10.1038/s41597-025-06513-4
- Mohanty, S. P., Hughes, D. P., & Salathé, M. (2016). *Using Deep Learning for Image-Based Plant Disease Detection*. https://doi.org/10.3389/fpls.2016.01419
- Wen, J., Shi, Y., Zhou, X., & Xue, Y. (2020). *Crop Disease Classification on Inadequate Low-Resolution Target Images*. https://doi.org/10.3390/s20164601
- Shinde, T. (2025). *An Efficient and Scalable Framework for Lightweight Crop Disease Recognition in Low-Resource Settings*. https://openaccess.thecvf.com/content/CVPR2025W/V4A/html/Shinde_An_Efficient_and_Scalable_Framework_for_Lightweight_Crop_Disease_Recognition_CVPRW_2025_paper.html
