"""Check the archived AgriEye model and field metrics without running inference."""

from hashlib import sha256
import json
from pathlib import Path
import re


ROOT = Path(__file__).resolve().parent
CAMERA = ROOT.parent / "firmware" / "esp32-cam"
FIRMWARE = "9d7dae8bf4fdbffa5da0ddba9930fd61157d5c630f409bc93e80fab6756a4609"
CANDIDATE = "078d4ddcdac41df5a874eb320a630879a3650a0cf661b28ed15013b0d75eb331"


def check(condition, message):
    if not condition:
        raise ValueError(message)


def header(path):
    return bytes.fromhex("".join(re.findall(r"0x([0-9a-fA-F]{2})\b", path.read_text("utf-8"))))


def verify():
    manifest = json.loads((ROOT / "manifest.json").read_text("utf-8"))
    metrics = json.loads((ROOT / "metrics.json").read_text("utf-8"))
    check(metrics == manifest["metrics"], "Metrics disagree with the manifest")
    check(manifest["deployment_approved"] is False and manifest["status"] == "REVIEW_REQUIRED",
          "The candidate's review status changed")
    check(metrics["quality_gates"] == {"int8": True, "float_field_domain": False,
                                       "unknown_rejection": False}, "Unexpected evaluation decision")
    labels = (ROOT / "labels.txt").read_text("utf-8-sig").splitlines()
    check(len(labels) == 38 and labels == manifest["classes"], "Class order differs")

    candidate = (ROOT / "agri_eye_cam38_int8.tflite").read_bytes()
    check(len(candidate) == manifest["model"]["tflite_bytes"] == 159696, "Candidate length differs")
    check(sha256(candidate).hexdigest() == manifest["model"]["tflite_sha256"] == CANDIDATE,
          "Candidate digest differs")
    check(header(ROOT / "agri_eye_cam38_model_data.h") == candidate, "Candidate header differs")
    firmware = header(CAMERA / "agri_eye_model_data.h")
    check(len(firmware) == 154864 and sha256(firmware).hexdigest() == FIRMWARE,
          "Firmware no longer contains the retained model")

    results = {}
    for name, record, samples, correct in (
        ("PlantVillage clean, float", metrics["float"]["plantvillage_clean"], 16869, 15452),
        ("Field validation, INT8", metrics["int8"], 1947, 264),
        ("Field test, INT8", metrics["int8_held_out_test"], 1932, 317),
    ):
        check(record["samples"] == samples and abs(record["accuracy"] * samples - correct) < 1e-8,
              f"{name} sample count or accuracy differs")
        results[name] = f"{correct:,}/{samples:,} ({correct / samples:.2%})"

    test = metrics["int8_held_out_test"]
    check(abs(test["class_coverage"] * len(labels) - 31) < 1e-8, "Test coverage differs")
    check(metrics["held_out_test_domain"] == "plantseg + plantwild + plantdoc test", "Test sources differ")
    cutoff = metrics["threshold_selection"]
    check(cutoff["mode"] == "diagnostic_fallback" and cutoff["held_out_gate_passed"] is False,
          "Threshold decision changed")
    accepted = cutoff["held_out_accepted_count"]
    check(accepted == 404 and abs(cutoff["held_out_accepted_precision"] * accepted - 125) < 1e-8,
          "Accepted predictions differ")
    results["Accepted known test images"] = f"{accepted:,}/{test['samples']:,}"
    results["Correct among accepted"] = f"125/{accepted}"
    results["Candidate"] = manifest["status"]
    return results


if __name__ == "__main__":
    print(json.dumps(verify(), indent=2))
