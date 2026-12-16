# AgriEye camera data collection protocol

This plan describes a future device evaluation. The saved field result comes from three external datasets.

1. Use the same AI-Thinker ESP32-CAM and OV2640 intended for the trial. Set focus at the working distance. Record camera settings, lighting, capture date, plant, and session.
2. Capture 640 × 480 JPEG images with the leaf occupying roughly 60% to 85% of the frame. Start with diffuse light and also sample shade, glare, and backlighting. Review the central crop at the model input size of 96 × 96.
3. Aim for 200 to 500 examples per class across plants, leaves, dates, and locations. Keep all nearby frames of one leaf together. Assign groups to training, validation, or test before augmentation.
4. Label images independently of the model prediction. Include a separate unknown set for soil, pots, hands, empty backgrounds, severely blurred images, and conditions outside the label set.
5. Compare the same JPEG on the host and board. Check the input tensor, two highest scores, predicted labels, score gap, and unknown decision. Log any mismatch before reporting accuracy.
6. Select thresholds on validation data, freeze them, and evaluate once on the held-out groups. Report sample counts, class coverage, per-class results, unknown rejection, and precision among accepted images.

The [saved thresholds](preprocessing_contract.json) came from a diagnostic fallback. Keep them out of deployed firmware.
