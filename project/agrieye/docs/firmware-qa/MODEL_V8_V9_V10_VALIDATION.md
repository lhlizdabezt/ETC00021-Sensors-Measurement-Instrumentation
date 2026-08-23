# Kiểm định Ver8–Ver10 và điều kiện chạy V10.1

**Ngày rà soát:** 2026-08-10  
**Sinh viên:** Lương Hải Long — **MSSV:** 22207056

## Kết luận kỹ thuật

Không candidate nào trong Ver8, Ver9 hoặc Ver10 đủ điều kiện thay model đang chạy trong firmware. Model INT8 đã phê duyệt vẫn được giữ nguyên, kích thước 154.864 byte, SHA-256 `9d7dae8bf4fdbffa5da0ddba9930fd61157d5c630f409bc93e80fab6756a4609`.

- Ver8 chạy hết pipeline nhưng không đạt field, crop-confusion và OOD gate.
- Ver9 dừng trước train vì augmentation trộn `float16` với `float32` trong phép gamma.
- Ver10 đã sửa augmentation và dựng được dữ liệu, nhưng dừng trước train vì so fingerprint FP32 với mô hình dựng dưới global `mixed_float16` bằng ngưỡng tuyệt đối `1e-5`.
- V10.1 sửa lỗi kiểm định theo compute policy và bổ sung dữ liệu SD có nhãn người dùng. V10.1 **chưa được gọi là thành công** cho đến khi một lần Kaggle Run All mới trả `PASS_MULTIDOMAIN_GATES`.

## Ver8: thực thi thành công, chất lượng không đạt

| Phép đo | Kết quả |
|---|---:|
| PlantVillage clean accuracy / macro-F1 | 0,9160 / 0,9152 |
| OV2640 stress accuracy / macro-F1 | 0,4473 / 0,4346 |
| Field validation accuracy / macro-F1-present | 0,1346 / 0,1185 |
| Field held-out accuracy / macro-F1-present | 0,1667 / 0,1408 |
| Field INT8 validation accuracy / macro-F1-present | 0,1356 / 0,1215 |
| Field INT8 held-out accuracy / macro-F1-present | 0,1641 / 0,1388 |
| Crop confusion INT8 validation / held-out | 0,7658 / 0,6910 |
| OOD AUROC validation / held-out | 0,4458 / 0,5164 |
| INT8 accuracy drop | −0,0010 — chỉ gate lượng tử hóa đạt |

Ngưỡng fallback chỉ nhận 304/1.947 ảnh known, coverage 15,61% và precision 25,33%. Kết quả cuối là `REVIEW_REQUIRED`, `deployment_approved=false`. Artifact Ver8 SHA-256 `078d4ddcdac41df5a874eb320a630879a3650a0cf661b28ed15013b0d75eb331` bị khóa ở trạng thái từ chối.

## Ver9: lỗi hợp đồng dtype augmentation

Môi trường log dùng TensorFlow 2.20.0, Python 3.12.13, hai T4, `MirroredStrategy`, XLA và `mixed_float16`. `camera_augment` truyền ảnh `float16` cùng gamma `float32` vào `tf.image.adjust_gamma`, dẫn đến:

```text
TypeError: Input 'y' of 'Pow' Op has type float32 that does not match
type float16 of argument 'x'.
```

Đây là lỗi dtype, không phải thiếu GPU hoặc hết VRAM.

## Ver10: lỗi kiểm định khác compute policy

Ver10 đã chạy qua parsing, deduplication và smoke test augmentation FP32. Log xác nhận hai T4, global batch 512, XLA, `mixed_float16`, 107.094 tham số và 7.257.984 MAC.

Sau khi nạp trọng số source, notebook so `SOURCE_PROBE_OUTPUT` được sinh ở FP32 với output của mô hình dựng khi global policy đang là `mixed_float16`, rồi yêu cầu:

```python
assert PROBE_MAX_ABS_DIFF <= 1e-5
```

Hai output này không cùng compute contract; chênh lệch làm tròn FP16 có thể lớn hơn `1e-5` dù topology và trọng số đúng. Vì assertion nằm trước `fit`, Ver10 không huấn luyện và không tạo candidate. Tăng epoch hoặc GPU không thể sửa lỗi này.

## Sửa đổi trong V10.1

1. Dựng mô hình tham chiếu dưới policy `float32`, nạp trọng số và kiểm fingerprint source bằng ngưỡng nghiêm `1e-5`.
2. Dựng riêng mô hình train theo policy `mixed_float16`; kiểm finite, tổng xác suất, argmax và sai khác policy với ngưỡng `5e-3` trước khi train.
3. Decode và toàn bộ camera augmentation chạy FP32; mixed precision chỉ dùng trong CNN.
4. Dùng tối đa 256 ảnh/GPU, global batch 512 trên hai T4, 192.000 mẫu/epoch, `steps_per_execution=128` và trần 200 epoch.
5. Giữ early stopping, best-checkpoint restoration và field composite score; “maximum settings” không đồng nghĩa ép chạy đủ epoch khi validation đã suy giảm.
6. Đọc tùy chọn `/kaggle/input/agrieye-sd-field`; chỉ nhận `human_label`, bỏ nhãn dự đoán chưa xác nhận và khóa split theo `session`.
7. Giữ PlantSeg ROI chỉ ở train; validation/test ảnh đầy đủ; unknown validation và held-out OOD tách khỏi outlier exposure train.
8. Tăng representative set INT8 lên 4.096 và checkpoint evaluation lên 2.048 mẫu.

## Gate triển khai

Chỉ tích hợp model nếu đồng thời:

\[
G_{deploy}=G_{field}\land G_{INT8}\land G_{OOD}.
\]

- field macro-F1-present ≥ 0,65 và crop confusion ≤ 0,15;
- INT8 accuracy drop ≤ 0,03;
- accepted precision ≥ 0,90, coverage ≥ 0,40, unknown rejection ≥ 0,75;
- OOD AUROC ở validation và held-out ≥ 0,80;
- artifact ghi `deployment_approved=true` và tên `agri_eye_cam38_multidomain_esp32_export.zip`.

Nếu một điều kiện không đạt, notebook phải xuất `review_required.zip`; không đổi tên artifact để vượt gate.
