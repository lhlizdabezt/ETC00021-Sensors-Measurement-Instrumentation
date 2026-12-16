# AgriEye field evaluation plan

The [version 8 results](../../model-audit/MODEL_CARD.md) show why a clean image score alone cannot establish field performance. The camera software still uses the earlier embedded model. This note describes a follow-up experiment. The [validation history](MODEL_V8_V9_V10_VALIDATION.md) covers the two attempts that stopped before training.

## Separate camera and data effects

Check focus, illumination, framing, and JPEG artifacts before resizing a leaf to 96 × 96 pixels. Document which symptoms remain visible in the final crop. Compare the same file on the host and camera before attributing errors to the model. Use the [collection protocol](../../model-audit/camera_collection_protocol.md) for additional captures.

| Source | Intended use | Split control |
| --- | --- | --- |
| [PlantVillage](https://github.com/spMohanty/PlantVillage-Dataset) | Maintain coverage of 38 known classes and inspect simulated camera degradation | Report clean and stress results separately |
| [PlantDoc](https://github.com/pratikkayal/PlantDoc-Dataset) | Field scenes with annotated regions | Keep one representative box per image and class, grouping by original frame |
| [PlantWild](https://tqwei05.github.io/PlantWild/) | Field variation and unfamiliar classes | Review label mappings before combining sources |
| [PlantSeg](https://github.com/tqwei05/PlantSeg) | Lesion masks and full field images | Use lesion crops for training only and evaluate on full frames |
| Target ESP32-CAM | Device-specific lighting, framing, and blur | Use human-confirmed labels and group by capture session |

Individual datasets have different taxonomies and licenses. Separate conflicting labels before splitting. Keep validation and test examples out of hard-negative generation. Reserve unknown examples for calibration and a second independent set for evaluation.

## Evaluate a replacement model

1. Read metadata, align classes, remove exact duplicates across domains, and verify that capture groups do not cross splits. Check the augmentation pipeline for mismatched data types and nonfinite values.
2. Use mild geometric changes and JPEG degradation. Keep image processing in FP32. Use a 14-crop auxiliary loss during training while preserving 38 output classes for the device.
3. Check the FP32 reference before switching to mixed precision. Compare the two compute policies separately. Fine-tune the head, upper blocks, and full backbone in stages. Under two T4 GPUs the proposed batch is 512 examples. The 200-epoch ceiling is a limit, with early stopping and checkpoint restoration.
4. Score checkpoints using 75% equal-source field macro F1, 15% stress accuracy, and 10% clean accuracy, with a penalty for a drop on clean images.
5. Freeze the confidence and margin thresholds after validation. Report accepted precision, coverage, unknown rejection, and AUROC on the held-out split. Test quantized inference against the deployment criteria before changing firmware.

The [training notebook](../../training/AgriEye_OV2640_38Class_Field_Adapt_INT8.ipynb) uses a mirrored strategy, optional mixed precision, and parallel input operations. Consult the TensorFlow guides on [mixed precision](https://www.tensorflow.org/guide/mixed_precision), [distributed training](https://www.tensorflow.org/guide/distributed_training), [input performance](https://www.tensorflow.org/guide/data_performance), and [GPU profiling](https://www.tensorflow.org/guide/gpu_performance_analysis). The [PlantWild baseline](https://github.com/tqwei05/MVPDR), [Edge Impulse example](https://docs.edgeimpulse.com/tutorials/end-to-end/image-classification), and [ESP32-CAM demonstration](https://github.com/alankrantas/edge-impulse-esp32-cam-image-classification) are implementation references.

## References from the original brief

- Espressif Systems. *ESP32 Camera Driver*. https://github.com/espressif/esp32-camera
- Espressif Systems. *Arduino-ESP32 SD_MMC*. https://github.com/espressif/arduino-esp32/blob/master/libraries/SD_MMC/README.md
- Singh, D., et al. (2020). *PlantDoc: A Dataset for Visual Plant Disease Detection*. https://doi.org/10.1145/3371158.3371196
- Wei, T., et al. (2024). *Benchmarking In-the-Wild Multimodal Plant Disease Recognition and A Versatile Baseline*. https://doi.org/10.1145/3664647.3680599
- Wei, T., et al. (2026). *A Large-Scale In-the-wild Dataset for Plant Disease Segmentation*. https://doi.org/10.1038/s41597-025-06513-4
- Mohanty, S. P., Hughes, D. P., & Salathé, M. (2016). *Using Deep Learning for Image-Based Plant Disease Detection*. https://doi.org/10.3389/fpls.2016.01419
- Wen, J., Shi, Y., Zhou, X., & Xue, Y. (2020). *Crop Disease Classification on Inadequate Low-Resolution Target Images*. https://doi.org/10.3390/s20164601
- Shinde, T. (2025). *An Efficient and Scalable Framework for Lightweight Crop Disease Recognition in Low-Resource Settings*. https://openaccess.thecvf.com/content/CVPR2025W/V4A/html/Shinde_An_Efficient_and_Scalable_Framework_for_Lightweight_Crop_Disease_Recognition_CVPRW_2025_paper.html
