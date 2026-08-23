"""Build report figures directly from the immutable model-export CSV files."""

from pathlib import Path
import csv

import matplotlib.pyplot as plt


ROOT = Path(__file__).resolve().parents[1]
EXPORT = ROOT.parent / "agri_eye_cam38_multidomain_export"
ASSETS = ROOT / "assets"

plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 11})


def read_csv(name: str) -> list[dict[str, str]]:
    with (EXPORT / name).open(encoding="utf-8-sig", newline="") as stream:
        return list(csv.DictReader(stream))


def save_training_history() -> None:
    rows = read_csv("training_history.csv")
    epochs = list(range(1, len(rows) + 1))
    phases = [row["phase"].replace("_", " ") for row in rows]
    train_acc = [100 * float(row["accuracy"]) for row in rows]
    valid_acc = [100 * float(row["val_accuracy"]) for row in rows]
    train_loss = [float(row["loss"]) for row in rows]
    valid_loss = [float(row["val_loss"]) for row in rows]

    fig, axes = plt.subplots(1, 2, figsize=(13.5, 4.8), constrained_layout=True)
    for axis, train, valid, title, ylabel in (
        (axes[0], train_acc, valid_acc, "Độ chính xác trong quá trình huấn luyện", "Accuracy (%)"),
        (axes[1], train_loss, valid_loss, "Hàm mất mát trong quá trình huấn luyện", "Loss"),
    ):
        axis.plot(epochs, train, marker="o", linewidth=2.1, label="Train")
        axis.plot(epochs, valid, marker="s", linewidth=2.1, label="Validation")
        axis.set(title=title, xlabel="Epoch liên tiếp qua các pha", ylabel=ylabel)
        axis.grid(alpha=0.28)
        axis.legend(frameon=False)
    for index in range(1, len(phases)):
        if phases[index] != phases[index - 1]:
            for axis in axes:
                axis.axvline(index + 0.5, color="#555555", linestyle="--", linewidth=1)
    axes[0].set_ylim(bottom=0)
    fig.suptitle("Artifact huấn luyện AgriEye: train và validation", fontweight="bold")
    fig.savefig(ASSETS / "training_history_from_export.png", dpi=220, bbox_inches="tight")
    plt.close(fig)


def save_candidate_comparison() -> None:
    rows = read_csv("candidate_metrics.csv")
    labels = [row["candidate"].replace("_", "\n") for row in rows]
    clean = [100 * float(row["clean_accuracy"]) for row in rows]
    stress = [100 * float(row["stress_accuracy"]) for row in rows]
    field = [100 * float(row["field_macro_f1_present"]) for row in rows]
    x = list(range(len(rows)))
    width = 0.25
    fig, axis = plt.subplots(figsize=(11.8, 5.6), constrained_layout=True)
    axis.bar([v - width for v in x], clean, width, label="Clean accuracy")
    axis.bar(x, stress, width, label="OV2640-stress accuracy")
    axis.bar([v + width for v in x], field, width, label="Field macro-F1 (lớp hiện diện)")
    axis.set(
        title="So sánh checkpoint từ candidate_metrics.csv",
        ylabel="Chỉ số (%)",
        xlabel="Checkpoint",
        xticks=x,
        xticklabels=labels,
        ylim=(0, 105),
    )
    axis.grid(axis="y", alpha=0.28)
    axis.legend(ncol=3, frameon=False, loc="upper center", bbox_to_anchor=(0.5, -0.18))
    fig.savefig(ASSETS / "candidate_metrics_from_export.png", dpi=220, bbox_inches="tight")
    plt.close(fig)


def save_dataset_inventory() -> None:
    rows = read_csv("dataset_inventory.csv")
    kept = [row for row in rows if row["source"] not in {"esp32cam", "field"}]
    sources = sorted({row["source"] for row in kept})
    split_order = ("train", "valid", "test")
    colors = {"train": "#1b9e77", "valid": "#7570b3", "test": "#d95f02"}
    fig, axis = plt.subplots(figsize=(11.8, 5.4), constrained_layout=True)
    left = [0] * len(sources)
    for split in split_order:
        values = []
        for source in sources:
            matched = [row for row in kept if row["source"] == source and row["split"].startswith(split)]
            values.append(sum(int(row["images"]) for row in matched))
        axis.barh(sources, values, left=left, label=split, color=colors[split])
        left = [a + b for a, b in zip(left, values)]
    axis.set(title="Quy mô dữ liệu đã ánh xạ theo nguồn và split", xlabel="Số ảnh")
    axis.grid(axis="x", alpha=0.28)
    axis.legend(frameon=False, ncol=3, loc="lower right")
    fig.savefig(ASSETS / "dataset_inventory_from_export.png", dpi=220, bbox_inches="tight")
    plt.close(fig)


if __name__ == "__main__":
    save_training_history()
    save_candidate_comparison()
    save_dataset_inventory()
