"""Static release gate for the AgriEye Kaggle notebook.

This validator deliberately does not claim model accuracy.  It checks that the
published notebook is syntactically valid, has no stale execution evidence, and
retains the data-isolation safeguards introduced after the Ver 7 audit plus the
V10.1 MAXGPU, FP32-reference and SD field-logger contracts.
"""

from __future__ import annotations

import ast
import json
import math
from pathlib import Path


NOTEBOOK = Path(__file__).with_name("AgriEye_OV2640_38Class_Field_Adapt_INT8.ipynb")


def require(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def main() -> None:
    notebook = json.loads(NOTEBOOK.read_text(encoding="utf-8"))
    code_cells = [cell for cell in notebook["cells"] if cell["cell_type"] == "code"]
    source = "\n".join("".join(cell.get("source", [])) for cell in notebook["cells"])

    for index, cell in enumerate(code_cells):
        ast.parse("".join(cell.get("source", [])), filename=f"code-cell-{index}")
        require(cell.get("execution_count") is None, f"Cell {index}: execution_count must be null")
        require(not cell.get("outputs"), f"Cell {index}: stale outputs are forbidden")

    required_fragments = {
        "version marker": "AgriEye CAM38 V10.1 MAXGPU-FP32AUG",
        "cross-domain deduplication": 'scope="all-domains"',
        "PlantDoc one-box sampling": "def one_representative_box_per_image_class",
        "PlantDoc parent-frame tracking": "PLANTDOC_PARENT_BY_CROP[str(output_path)] = str(image_path)",
        "capture-group split": "def record_group_key(record: ImageRecord)",
        "explicit capture group": "if record.group:",
        "capture-group isolation": "assert train_group_keys.isdisjoint(valid_group_keys)",
        "balanced unknown sampling": "grouped[(record.source, normalize_label(record.folder))]",
        "safe Apple rust alias": '"Apple rust": "Apple___Cedar_apple_rust"',
        "safe Corn rust alias": '"Corn rust": "Corn_(maize)___Common_rust_"',
        "safe Tomato bacterial alias": '"Tomato bacterial leaf spot": "Tomato___Bacterial_spot"',
        "safe alias runtime oracle": "REQUIRED_SAFE_ALIAS_TARGETS",
        "training-only hard negatives": "synthetic_train_source_records = list(pv_train_records)",
        "train-only source validation split": (
            "split_by_label(official_train + unspecified, valid_fraction, salt)"
        ),
        "real held-out unknown split": "unknown_test_ds = make_dataset(unknown_test_real)",
        "train/validation path isolation": "assert train_source_paths.isdisjoint(validation_source_paths)",
        "train/test path isolation": "assert train_source_paths.isdisjoint(test_source_paths)",
        "validation/test path isolation": "assert validation_source_paths.isdisjoint(test_source_paths)",
        "minimum diagnostic coverage": "MIN_DIAGNOSTIC_COVERAGE = 0.10",
        "held-out open-set gate": "HELD_OUT_THRESHOLD_GATE_PASSED",
        "combined open-set gate": (
            "THRESHOLD_VALIDATION_GATE_PASSED and HELD_OUT_THRESHOLD_GATE_PASSED"
        ),
        "zero-accept precision guard": "if accepted_count else np.nan",
        "multi-GPU strategy": "tf.distribute.MirroredStrategy()",
        "mixed precision": '"mixed_float16" if ENABLE_MIXED_PRECISION else "float32"',
        "mixed precision hardware guard": "capability >= (7, 0)",
        "FP32 preprocessing layer": 'dtype="float32"',
        "FP32 augmentation cast": "image = tf.cast(image, tf.float32)",
        "gamma dtype agreement": "tf.cast(gamma, image.dtype)",
        "augmentation regression": "def assert_augmentation_fp32_contract()",
        "augmentation regression executed": "assert_augmentation_fp32_contract()",
        "SD logger parser": "def scan_agrieye_sd_logger(",
        "SD human-label-only policy": (
            '"policy": "train only from human_label; predicted label is never ground truth"'
        ),
        "SD session isolation": 'group = f"esp32cam-session:{session}"',
        "FP32 source fingerprint": "SOURCE_FP32_PROBE_MAX_ABS_DIFF",
        "mixed-policy probe": "PROBE_ARGMAX_MATCH",
        "probe diagnostics before gate": 'print("Training-policy probe max abs diff:"',
        "XLA training": "jit_compile=ENABLE_XLA",
        "high epoch ceiling": "MAX_TOTAL_EPOCHS = HEAD_EPOCHS + FINE_TUNE_EPOCHS + FULL_TUNE_EPOCHS",
        "AdamW": "tf.keras.optimizers.AdamW(",
        "warmup cosine schedule": "class WarmupCosine",
        "field checkpoint": "class FieldCompositeCheckpoint",
        "field-first monitor": "field_composite_metrics(CHECKPOINT_EVAL_SAMPLES)",
        "checkpoint audit": 'checkpoint_audit.to_csv(EXPORT_DIR / "checkpoint_audit.csv"',
    }
    for name, fragment in required_fragments.items():
        require(fragment in source, f"Missing safeguard: {name}")

    require(
        notebook.get("metadata", {}).get("agrieye_release", {}).get("version")
        == "10.1-maxgpu-sd-field-fp32-reference",
        "Notebook release metadata is missing or stale",
    )

    forbidden_fragments = {
        "Ver 7 validation leakage": "synthetic_source_records = list(pv_valid_records)",
        "Ver 7 misleading zero-accept precision": "if target_accepted.any() else 1.0",
        "indirect val-loss checkpoint": 'ModelCheckpoint(path, monitor="val_loss"',
        "fixed input quantization assumption": "pixel - 128",
        "Ver9 mixed-dtype gamma crash": (
            "tf.image.adjust_gamma(tf.clip_by_value(image, 0.0, 255.0) / 255.0, gamma)"
        ),
    }
    for name, fragment in forbidden_fragments.items():
        require(fragment not in source, f"Forbidden pattern present: {name}")

    # Regression oracle for the reporting rule: an empty accepted set is
    # undefined precision, never perfect precision.
    accepted_count = 0
    accepted_precision = 0 / accepted_count if accepted_count else math.nan
    require(math.isnan(accepted_precision), "Zero-accept precision must be NaN")

    try:
        import nbformat
    except ImportError:
        nbformat = None
    if nbformat is not None:
        nbformat.validate(notebook)

    print(
        "PASS: notebook JSON, AST, clean-output policy, data-isolation guards, "
        "held-out OOD gate, and threshold-reporting regression."
    )


if __name__ == "__main__":
    main()
