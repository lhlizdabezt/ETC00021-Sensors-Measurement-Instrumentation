<p align="center">
  <img src="assets/course-hero.svg" alt="ETC00021 Sensors, Measurement and Instrumentation academic portfolio" width="100%" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/status-academic%20portfolio-0f766e?style=flat-square" alt="Academic portfolio status" />
  <img src="https://img.shields.io/badge/AgriEye-v3.4.0-2563eb?style=flat-square" alt="AgriEye version 3.4.0" />
  <img src="https://img.shields.io/badge/ESP32--CAM-edge%20vision-334155?style=flat-square" alt="ESP32-CAM edge vision" />
  <img src="https://img.shields.io/badge/reports-Typst-f59e0b?style=flat-square" alt="Reports authored in Typst" />
</p>

# ETC00021 - Sensors, Measurement and Instrumentation

This repository is the public academic record for **ETC00021 Sensors, Measurement, and Instrumentation** at the Faculty of Electronics and Telecommunications, VNUHCM - University of Science. Its main project is **AgriEye**, an offline ESP32-based prototype that combines environmental sensing, an OLED sensor node, local camera streaming and 38-class plant-leaf inference.

The repository is evidence-first: it includes reports, reviewable application source, model manifests and metrics, a training notebook, hardware design files and presentation material. Existing class submissions remain in Vietnamese; all repository guidance and status statements are in US English.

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
    <td align="center">Shared sensor-node KiCad preview; contribution attribution is listed below</td>
    <td align="center">Field-sensor prototype evidence from the AgriEye course project</td>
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

The multidomain model export in this repository is **not deployment-approved**. Reporting this limit is part of the engineering result, not an omitted success claim.

| Metric | Recorded result |
|---|---:|
| PlantVillage clean float accuracy | 91.60% |
| Held-out field INT8 accuracy | 16.41% |
| Held-out field INT8 macro-F1 on present classes | 13.88% |
| Held-out unknown rejection | 80.17% |
| Deployment decision | `REVIEW_REQUIRED` / `deployment_approved=false` |

The firmware release therefore retains the previously approved embedded model. See the [model card](project/agrieye/model-audit/MODEL_CARD.md), [metrics](project/agrieye/model-audit/metrics.json) and [validation record](project/agrieye/docs/firmware-qa/MODEL_V8_V9_V10_VALIDATION.md) before interpreting any accuracy figure.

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
typst compile project/agrieye/report/main.typ project/agrieye/report/group-report.pdf
typst compile project/agrieye/report/BaoCaoCaNhan.typ project/agrieye/report/personal-report-luong-hai-long.pdf
typst compile assignments/photodiode/main.typ assignments/photodiode/photodiode-bpw34-report.pdf
```

### 3. Build the firmware

The Git tree contains the application-specific source for review. Download the [AgriEye v3.4.0 complete QA bundle](https://github.com/lhlizdabezt/ETC00021-Sensors-Measurement-Instrumentation/releases/tag/v1.0.1) for the vendored TensorFlow Lite Micro tree, prebuilt binaries and verified flasher.

Before flashing:

1. Set `WIFI_SSID` and `WIFI_PASSWORD` in `AgriEye_ESP32CAM_Portable.ino`, or leave the station credentials unchanged to use access-point mode.
2. Replace `CHANGE_ME_BEFORE_FLASHING` with a strong access-point password of at least eight characters.
3. Select the correct ESP32 board and serial port.
4. Use a stable 5 V supply and verify wiring against the schematic.
5. Treat browser-mock and clean-build results as software evidence only; complete the hardware tests listed in the QA report.

### 4. Reproduce the model audit

Open [`AgriEye_OV2640_38Class_Field_Adapt_INT8.ipynb`](project/agrieye/training/AgriEye_OV2640_38Class_Field_Adapt_INT8.ipynb) in Kaggle or Jupyter. Dataset licenses and paths must be configured separately; this repository deliberately does not redistribute dataset images. A candidate may replace the firmware model only after all field, INT8 and open-set gates pass.

## Reports and authorship

| Deliverable | Primary attribution |
|---|---|
| AgriEye camera, dataset, notebook, TFLM model, local web interface and microSD workflow | Luong Hai Long - 22207056 |
| MKE-S12 driver and sensor-node schematic | Nguyen Tuan Kiet - 24207024 |
| MKE-S13 driver, component preparation, node assembly and OLED work | Tran Tan Dat - 24207008 |
| BPW34 photodiode assignment | Luong Hai Long - 22207056 |

The signed course allocation is preserved in [`work-assignment.pdf`](project/agrieye/report/work-assignment.pdf). The reports define the authoritative contribution boundary.

## Frequently asked questions

**Is AgriEye production-ready?**  
No. It is an academic prototype. Hardware endurance, calibration, latency, memory and field accuracy still require controlled validation.

**Why is the complete TensorFlow Lite source not committed?**  
The full verified dependency tree is packaged in the release asset. Keeping it out of Git avoids a large vendored-history duplicate while retaining a reproducible course deliverable.

**Why do some documents remain in Vietnamese?**  
They are the original faculty submissions. Translating them would alter the assessed artifact; this README provides the English navigation and evidence summary.

## Academic and safety notice

See [NOTICE.md](NOTICE.md). Do not use this repository as a calibrated measurement reference, agricultural diagnosis service or safety-critical controller. Preserve third-party notices when redistributing the release bundle.

## Contact

**Luong Hai Long** - [GitHub](https://github.com/lhlizdabezt) - [LinkedIn](https://www.linkedin.com/in/lhlizdabezt) - [22207056@student.hcmus.edu.vn](mailto:22207056@student.hcmus.edu.vn)
