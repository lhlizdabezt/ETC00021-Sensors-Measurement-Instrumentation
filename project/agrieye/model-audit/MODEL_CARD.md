# AgriEye CAM38 MultiDomain model card

- Status: `REVIEW_REQUIRED`
- Deployment approved: `False`
- Output: 38 lớp đã biết + reject option `UNKNOWN=-1`
- Initialization: full pretrained TinyPlantNetV2 38-class checkpoint
- Training domains: PlantVillage, PlantWild, PlantDoc, PlantSeg v2, OV2640 degradation
- Unknown strategy: uniform-target outlier exposure + confidence/margin calibration
- Selected checkpoint: `full_backbone_adapted`
- Parameters: 107,094
- Estimated MACs: 7,257,984
- TFLite size: 159,696 byte
- TFLite SHA-256: `078d4ddcdac41df5a874eb320a630879a3650a0cf661b28ed15013b0d75eb331`
- Validation domain: plantseg + plantwild + plantdoc validation
- Held-out test domain: plantseg + plantwild + plantdoc test
- Held-out INT8 result: 0.1641 accuracy, 0.1388 macro-F1-present
- PlantSeg train-only lesion ROI created: 883
- Conflicting-label exact-duplicate groups quarantined: 174
- INT8 accuracy: 0.1356
- INT8 macro-F1 on present field classes: 0.1215
- Crop confusion: 0.7658
- OOD AUROC validation by confidence: 0.4458
- OOD AUROC held-out: 0.5164
- Threshold selection: `diagnostic_fallback`
- Accepted known samples at threshold: 304/1947 (15.61%)
- Accepted precision / unknown rejection: 0.2533 / 0.8269

PlantWild và PlantSeg có điều kiện giấy phép riêng; package chỉ chứa model/metrics/audit, không sao chép ảnh dataset. Nếu `Deployment approved` là `False`, model chỉ dùng để phân tích và tuyệt đối không thay model firmware. `PASS_MULTIDOMAIN_GATES` vẫn chưa thay thế kiểm thử latency, RAM và ảnh ground-truth chụp từ đúng ESP32-CAM.
