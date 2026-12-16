# AgriEye CAM38 model card

**Decision for the version 8 candidate — retain the existing camera model.** The candidate passed the quantization check but failed the field and unknown-rejection criteria. The [manifest](manifest.json) records the decision as `REVIEW_REQUIRED` with deployment disabled.

The model assigns a leaf image to one of 38 classes. A separate confidence and margin check can return an unknown result. The training run adapted a pretrained TinyPlantNetV2 checkpoint using PlantVillage, PlantWild, PlantDoc, PlantSeg v2, and simulated camera degradation. The selected checkpoint has 107,094 parameters and an estimated 7,257,984 multiply-accumulate operations.

## What the saved run measured

| Domain and split | Format | Correct / total | Accuracy | Macro F1 across classes present |
| --- | --- | ---: | ---: | ---: |
| PlantVillage, clean evaluation | Floating point | 15,452 / 16,869 | 91.60% | 0.9152 |
| PlantSeg, PlantWild, and PlantDoc, validation | INT8 | 264 / 1,947 | 13.56% | 0.1215 |
| PlantSeg, PlantWild, and PlantDoc, held-out test | INT8 | 317 / 1,932 | 16.41% | 0.1388 |

The counts follow from the sample totals and full-precision accuracy in [metrics.json](metrics.json). The test set covered 31 of the 38 classes. The clean and field results differ in both data and numeric format. They cannot isolate the effect of quantization. No field image in this table represents a new measurement with the assembled camera.

The fallback thresholds accepted 404 of 1,932 known test images. Of those 404, the classifier identified 125 correctly (30.94%). This conditional result describes a subset. The 16.41% result above covers all known test images. Confidence distinguished known from unknown test inputs with an area under the receiver operating characteristic curve of 0.5164.

## Reproduce the record check

From the repository root, use Python 3.9 or later.

~~~bash
python project/agrieye/model-audit/check_results.py
~~~

The [checker](check_results.py) compares the recorded split sizes and metrics with the manifest, checks the label order, and reads the model arrays directly from the two C++ headers. It requires no external packages, dataset, or hardware. It checks the saved results without rerunning inference or verifying sample identities.

| Artifact | Bytes | SHA-256 |
| --- | ---: | --- |
| Candidate INT8 file and its header | 159,696 | 078d4ddcdac41df5a874eb320a630879a3650a0cf661b28ed15013b0d75eb331 |
| Camera firmware model | 154,864 | 9d7dae8bf4fdbffa5da0ddba9930fd61157d5c630f409bc93e80fab6756a4609 |

The data audit quarantined 174 groups with conflicting labels. The 883 PlantSeg lesion crops were for training only. PlantWild and PlantSeg carry separate terms. This package excludes the original dataset images. See the [camera protocol](camera_collection_protocol.md) for a proposed device test and the [validation history](../docs/firmware-qa/MODEL_V8_V9_V10_VALIDATION.md) for later development.
