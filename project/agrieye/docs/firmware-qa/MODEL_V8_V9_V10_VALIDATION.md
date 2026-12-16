# AgriEye model validation history

The August 10, 2026 review by Luong Hai Long retained the existing camera model. The version 8 candidate failed two checks. Versions 9 and 10 stopped before training. Version 10.1 records a revised procedure, with no successful deployment result claimed.

## Version 8 results

The [model card](../../model-audit/MODEL_CARD.md) reports the test domains and denominators. These are saved evaluation outputs. The board measurements required for deployment are separate.

| Split | Format | Accuracy | Macro F1 on classes present |
| --- | --- | ---: | ---: |
| PlantVillage clean | Float | 0.9160 | 0.9152 |
| OV2640 stress simulation | Float | 0.4473 | 0.4346 |
| Field validation | Float | 0.1346 | 0.1185 |
| Field validation | INT8 | 0.1356 | 0.1215 |
| Held-out field test | Float | 0.1667 | 0.1408 |
| Held-out field test | INT8 | 0.1641 | 0.1388 |

The INT8 crop confusion rates were 0.7658 on validation and 0.6910 on the test split. The corresponding confidence-based out-of-distribution AUROCs were 0.4458 and 0.5164. The fallback rule accepted 304 of 1,947 known validation images and 404 of 1,932 known test images. Validation precision among accepted images was 25.33%. The candidate passed only the quantization check. See the [original metrics](../../model-audit/metrics.json).

## Why versions 9 and 10 stopped

In version 9, TensorFlow 2.20.0 received float16 pixels and a float32 gamma value in tf.image.adjust_gamma. The power operator rejected the mismatched types. The run used Python 3.12.13, two T4 GPUs, XLA, and mixed precision.

Version 10 passed the augmentation check. The notebook then compared an FP32 reference output with a mixed-precision model at an absolute tolerance of 0.00001. The difference could include rounding from the compute policy. Training never began.

## Version 10.1 procedure

1. Load the source weights under float32 and check the reference output at a tolerance of 0.00001.
2. Check the training model separately. Inspect finite values, probability sums, the highest-scoring class, and compute-policy differences at a tolerance of 0.005. Keep image decoding and augmentation in FP32.
3. Use up to 256 images per GPU, 192,000 draws per epoch, and a 200-epoch ceiling with early stopping and restoration of the best checkpoint.
4. Include only human-confirmed microSD labels. Group sessions before splitting and reserve lesion crops for training. Keep unknown test inputs separate from training and threshold calibration.
5. Use 4,096 representative images for INT8 conversion and 2,048 examples for checkpoint evaluation.

The [notebook](../../training/AgriEye_OV2640_38Class_Field_Adapt_INT8.ipynb) requires field macro F1 of at least 0.65, crop confusion at most 0.15, and an INT8 accuracy loss at most 0.03. Accepted precision must reach 0.90, coverage 0.40, unknown rejection 0.75, and validation and held-out AUROC 0.80. Only an approved export may replace the current model. Keep a failed candidate in its review package.
