# AgriEye model verification and setup guide

The [English model card](project/agrieye/model-audit/MODEL_CARD.md) separates the rejected INT8 candidate from the retained camera model. The candidate correctly classified 317 of 1,932 held-out PlantSeg, PlantWild, and PlantDoc images. The [setup guide](project/agrieye/docs/firmware-qa/README_FIRST.md) distinguishes source configuration from the original prebuilt firmware.

Run the [model checker](project/agrieye/model-audit/check_results.py) to compare the saved results, ordered labels, model lengths, and SHA-256 digests. The original reports, firmware, training notebook, and images are unchanged. The [v1.0.0 release](https://github.com/lhlizdabezt/ETC00021-Sensors-Measurement-Instrumentation/releases/tag/v1.0.0) contains the complete firmware and course submissions.

## Sensors, Measurement, and Instrumentation v1.0.2

- Corrected the polarity, field direction, and carrier-flow labels in the silicon PIN photodiode diagram.
- Added the diagram and BPW34 report to the repository overview.

The AgriEye firmware, model audit, and original course reports are unchanged. Get the earlier source archive from [v1.0.1](https://github.com/lhlizdabezt/ETC00021-Sensors-Measurement-Instrumentation/releases/tag/v1.0.1).
