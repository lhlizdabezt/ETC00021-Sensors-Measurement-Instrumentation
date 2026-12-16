# ESP32-CAM model interfaces

The version 8 files in this directory describe a rejected candidate. Leave the model in [the camera sketch](../firmware/esp32-cam) in place. The [model card](MODEL_CARD.md) explains the decision.

| Setting | Camera firmware | Version 8 candidate |
| --- | ---: | ---: |
| Minimum top-class probability | 0.700 | 0.325 |
| Minimum gap between the two highest probabilities | 0.100 | 0.020 |
| Model size in bytes | 154,864 | 159,696 |

The candidate thresholds served only to inspect errors. See the [firmware configuration](../firmware/esp32-cam/agri_eye_model_config.h) and [candidate configuration](agri_eye_cam38_config.h) for the constants.

1. Decode the 640 × 480 JPEG into RGB888, take the central 480 × 480 square, and resize it to 96 × 96 using bilinear interpolation.
2. Keep RGB channel order. Both configurations use an input scale of 1 and zero point of −128, so a pixel value of 128 maps to 0.
3. The [operator list](agri_eye_cam38_ops.txt) includes convolution, depthwise convolution, fully connected, mean, and softmax. The output probability is the signed byte plus 128, divided by 256.
4. Compare the highest probability and the gap to the second-highest probability against the thresholds for that model. If either falls below its threshold, report the unknown class (−1).

The camera serves inference on demand through the inference endpoint. A live MJPEG stream does not imply continuous classification.
