<p align="center">
  <img src="assets/course-hero.svg" alt="ETC00021 Sensors, Measurement and Instrumentation academic portfolio" width="100%" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/status-academic%20portfolio-0f766e?style=flat-square" alt="Academic portfolio status" />
  <img src="https://img.shields.io/badge/AgriEye-v3.4.0-2563eb?style=flat-square" alt="AgriEye version 3.4.0" />
  <img src="https://img.shields.io/badge/ESP32--CAM-edge%20vision-334155?style=flat-square" alt="ESP32-CAM edge vision" />
  <img src="https://img.shields.io/badge/reports-Typst-f59e0b?style=flat-square" alt="Reports authored in Typst" />
</p>

# ETC00021 — Sensors, Measurement, and Instrumentation

This repository is the public academic record for **ETC00021 Sensors, Measurement, and Instrumentation** at the Faculty of Electronics and Telecommunications, VNUHCM - University of Science. Its main project is **AgriEye**, an offline ESP32-based prototype that combines environmental sensing, an OLED sensor node, local camera streaming and 38-class plant-leaf inference.

Start with the AgriEye bench images and model results below. The repository includes the application firmware, training notebook, model audit, KiCad files, and course submissions. The submitted reports and slides retain their original Vietnamese text. The [setup guide](project/agrieye/docs/firmware-qa/README_FIRST.md) and [model card](project/agrieye/model-audit/MODEL_CARD.md) explain the project in English.

## Project evidence

<table>
  <tr>
    <td width="50%"><img src="project/agrieye/report/assets/camera_bench_20260820_102423.jpg" alt="ESP32-CAM bench test facing a tomato image" width="100%" /></td>
    <td width="50%"><img src="project/agrieye/report/assets/phone_web_20260820_234617.jpg" alt="AgriEye local camera and inference interface on a phone" width="100%" /></td>
  </tr>
  <tr>
    <td align="center">ESP32-CAM image-capture bench test</td>
    <td align="center">Local camera and inference interface</td>
  </tr>
</table>

<table>
  <tr>
    <td width="50%"><img src="project/agrieye/hardware/kicad/AgriEye_NodeCamBien_Preview.png" alt="KiCad preview of the AgriEye ESP32 NodeMCU sensor node" width="100%" /></td>
    <td width="50%"><img src="project/agrieye/report/assets/field_20260820_093302.jpg" alt="AgriEye field-sensor prototype evidence" width="100%" /></td>
  </tr>
  <tr>
    <td align="center">Sensor-node schematic by Nguyen Tuan Kiet</td>
    <td align="center">AgriEye field sensor prototype</td>
  </tr>
</table>

## System scope

| Subsystem | Engineering role | Repository evidence |
|---|---|---|
| ESP32-CAM + OV2640 | Local MJPEG stream, TensorFlow Lite Micro inference and microSD logging | [`firmware/esp32-cam`](project/agrieye/firmware/esp32-cam) |
| NodeMCU-32S | SH1106 OLED and custom BH1750, MKE-S12 and MKE-S13 drivers | [`firmware/nodemcu-sensors`](project/agrieye/firmware/nodemcu-sensors) |
| CAM38 model | 96 x 96 INT8 classifier with 38 known classes and an unknown option | [`model-audit`](project/agrieye/model-audit) |
| Training workflow | Multidomain adaptation, deduplication, field evaluation and export checks | [`training`](project/agrieye/training) |
| Hardware | KiCad schematic, BOM, netlist, ERC report and rendered outputs | [`hardware`](project/agrieye/hardware) |
| Academic record | Group report, individual report and contribution assignment | [`report`](project/agrieye/report) |

## Model status: review required

The team retained the previous camera model. The proposed INT8 replacement failed the field and unknown-rejection checks. The team evaluated it on PlantSeg, PlantWild, and PlantDoc. The clean PlantVillage run used different images and floating-point inference.

| Metric | Recorded result |
|---|---:|
| PlantVillage clean float accuracy | 15,452 of 16,869 (91.60%) |
| Held-out field INT8 accuracy | 317 of 1,932 (16.41%) |
| Held-out field INT8 macro F1 across 31 represented classes | 0.1388 |
| Held-out unknown rejection | 80.17% |
| Deployment decision | `REVIEW_REQUIRED` / `deployment_approved=false` |

See the [model card](project/agrieye/model-audit/MODEL_CARD.md), [metrics](project/agrieye/model-audit/metrics.json) and [validation record](project/agrieye/docs/firmware-qa/MODEL_V8_V9_V10_VALIDATION.md) before interpreting any accuracy figure.

## BPW34 photodiode study

![Cross section of a reverse-biased silicon PIN photodiode showing the anode, cathode, field direction, and carrier separation](assignments/photodiode/assets/pin_structure.svg)

The [BPW34 report](assignments/photodiode/photodiode-bpw34-report.pdf) derives responsivity and quantum efficiency from the datasheet test conditions and examines transimpedance gain, noise, and bandwidth. The diagram shows the junction field pointing from N+ to P+ under reverse bias. [Hamamatsu technical note](https://www.hamamatsu.com/content/dam/hamamatsu-photonics/sites/documents/99_SALES_LIBRARY/ssd/si_pd_kspd9001e.pdf#page=2)

## Repository map

```text
assignments/photodiode/        BPW34 photodiode report and Typst source
project/agrieye/docs/          Firmware QA and model-validation records
project/agrieye/firmware/      Reviewable application-specific source
project/agrieye/hardware/      KiCad design and schematic guide
project/agrieye/model-audit/   Model, manifests, metrics and audit tables
project/agrieye/presentation/  Slides, poster and proposal
project/agrieye/report/        Team and individual academic reports
project/agrieye/training/      Kaggle/Jupyter notebook and release validator
```

## Quick start

### 1. Clone the repository

```bash
git clone https://github.com/lhlizdabezt/ETC00021-Sensors-Measurement-Instrumentation.git
cd ETC00021-Sensors-Measurement-Instrumentation
```

### 2. Review or compile the reports

Install [Typst](https://typst.app/open-source/) and run:

```bash
mkdir -p build/review
typst compile project/agrieye/report/main.typ build/review/group-report.pdf
typst compile project/agrieye/report/BaoCaoCaNhan.typ build/review/personal-report.pdf
typst compile assignments/photodiode/main.typ build/review/bpw34-report.pdf
```

### 3. Build the firmware

The Git tree contains the application-specific source for review. Download the [AgriEye v3.4.0 complete QA bundle](https://github.com/lhlizdabezt/ETC00021-Sensors-Measurement-Instrumentation/releases/download/v1.0.0/AgriEye_v3.4.0_complete_QA_bundle.zip) for the vendored TensorFlow Lite Micro tree, prebuilt binaries, and Windows flasher.

For a custom build, follow the [board setup instructions](project/agrieye/docs/firmware-qa/README_FIRST.md). Editing a sketch does not change a prebuilt binary.

1. Set `WIFI_SSID` and `WIFI_PASSWORD` in `AgriEye_ESP32CAM_Portable.ino`, or leave the station credentials unchanged to use access-point mode.
2. Replace `CHANGE_ME_BEFORE_FLASHING` with a strong access-point password of at least eight characters.
3. Select the correct ESP32 board and serial port.
4. Use a stable 5 V supply and verify wiring against the schematic.
5. Run the physical tests in the [QA record](project/agrieye/docs/firmware-qa/QA_REPORT.md). The original web tests used simulated responses.

### 4. Check the saved results

Run these two checks from the repository root with Python 3.11 or later. Both use the standard library.

~~~bash
python project/agrieye/model-audit/check_results.py
python project/agrieye/training/validate_notebook_release.py
~~~

The first check reads the version 8 metrics, verifies the test counts, and compares the candidate model with the model embedded in the firmware. The second checks the structure and data separation rules of the later version 10.1 notebook. Neither check trains a model or runs the camera.

To study the training procedure, open [`AgriEye_OV2640_38Class_Field_Adapt_INT8.ipynb`](project/agrieye/training/AgriEye_OV2640_38Class_Field_Adapt_INT8.ipynb) in Kaggle or Jupyter. Review the dataset licenses and configure the paths separately. The repository excludes training images. A candidate may replace the firmware model only after all field, INT8 and open-set gates pass.

## Reports and authorship

| Deliverable | Primary attribution |
|---|---|
| AgriEye camera, dataset, notebook, TFLM model, local web interface and microSD workflow | Luong Hai Long |
| MKE-S12 driver and sensor-node schematic | Nguyen Tuan Kiet |
| MKE-S13 driver, component preparation, node assembly and OLED work | Tran Tan Dat |
| BPW34 photodiode assignment | Luong Hai Long |

The signed course allocation is preserved in [`work-assignment.pdf`](project/agrieye/report/work-assignment.pdf). The reports define the authoritative contribution boundary.

## Frequently asked questions

**Is AgriEye production-ready?**  
AgriEye is an academic prototype. Hardware endurance, calibration, latency, memory use, and field accuracy still require controlled validation.

**Why is the complete TensorFlow Lite source not committed?**  
The full verified dependency tree is packaged in the release asset. Keeping it out of Git avoids a large vendored-history duplicate while retaining a reproducible course deliverable.

**Why do some documents remain in Vietnamese?**  
They are the original faculty submissions. This English guide keeps the assessed files intact.

## Academic and safety notice

See [NOTICE.md](NOTICE.md). Do not use this repository as a calibrated measurement reference, agricultural diagnosis service or safety-critical controller. Preserve third-party notices when redistributing the release bundle.

## Contact

**Luong Hai Long** - [GitHub](https://github.com/lhlizdabezt) - [LinkedIn](https://www.linkedin.com/in/lhlizdabezt) - [22207056@student.hcmus.edu.vn](mailto:22207056@student.hcmus.edu.vn)
