# OralCare v2

Local Django/PyTorch research screening application: five-class oral-image models, quality and unrelated-image rejection, Grad-CAM, experimental lesion segmentation, patient records, doctor review, feedback and multilingual PDFs.

**Not a diagnosis or a replacement for clinical examination.** The selected model detects only 49.09% of external cancer images at the evaluated threshold. A healthy or benign output cannot rule out disease. See the [measured model card](artifacts/MODEL_CARD.md).

## Start

Run `./start.ps1`, then open **http://127.0.0.1:8000/**. Existing environment: `.envapp/Scripts/python.exe`. New installations use `setup.ps1` with Python 3.12. Model binaries and datasets are ignored by Git and must be restored or trained for a source-only checkout.

Register an account. Local administrator credentials, if bootstrapped, are in ignored `private/local-access.txt`; never publish it. No LLM/API key is needed for image analysis.

| Feature | URL |
|---|---|
| Dashboard / upload and camera | `/dashboard/`, `/screenings/new/` |
| History / PDFs / patient profile | `/screenings/`, `/reports/`, `/profile/` |
| Doctor review | `/doctor/` |
| Administration / statistics | `/admin/`, `/research/` |
| Metrics and graphs | `/model-comparison/` |
| Models and dataset information | `/technology/` |
| About / visual workflow | `/about/`, `/how-it-works/` |

## Dataset and measured results

| Source | Original images | Use |
|---|---:|---|
| [SMART-OM v1](https://doi.org/10.6084/m9.figshare.31341790.v1), Madan Kumar et al., CC BY 4.0 | 2,469 | Development; expert lesion polygons |
| [Oral Images Dataset v2](https://doi.org/10.17632/mhjyrn35p4.2), Chandrashekar et al., CC BY 4.0 | 323 | Training-only; patient IDs absent |
| [BMIOCD v1](https://doi.org/10.17632/x4rkbb9zbk.1), Shahara Laila et al., CC BY 4.0 | 800 | Independent external test only |

Development data increased from 323 to **2,792 originals**: healthy 2,145; benign 165; normal variation 179; OPMD 125; malignant 178. Normal variants and OPMD retain their meanings. Augmentations are not counted as new images.

Split: **2,057 train / 383 validation / 352 internal test**. Patient and near-duplicate groups stay together. All 376 images without verifiable patient IDs are training-only. Internal validation/test contain no benign or malignant examples, so their internal sensitivity/AUC are unavailable. Cross-source patient identity cannot be independently verified. Healthy-heavy internal accuracy is not cancer-detection accuracy.

All four classifiers trained for six epochs; validation macro F1 selected **ResNet18-v2 before testing**. Training/validation accuracy and loss are saved. Training loss uses weighted cross entropy; validation loss is unweighted, so their scales differ.

| Model | Internal accuracy* | External accuracy | External cancer sensitivity | External ROC-AUC |
|---|---:|---:|---:|---:|
| CNN | 72.73% | 58.75% | 0.00% | 0.3269 |
| ResNet18 (selected) | 88.07% | 73.75% | 49.09% | 0.8140 |
| DenseNet121 | 85.80% | 69.13% | 25.76% | 0.8267 |
| EfficientNet-B0 | 74.43% | 72.38% | 36.97% | 0.8258 |

*Internal multiclass and external cancer/non-cancer scores measure different tasks. Full precision, sensitivity, specificity, F1, ROC-AUC, class support and confusion matrices are shown separately. These classifier scores precede application rejection gates.

## Features and limits

- JPEG/PNG/WebP; 10 MB / 24 MP limits; metadata removal; seven focus/exposure/resolution checks.
- Separate oral-versus-object detector: 98.30% oral acceptance and 100% rejection of 500 objects on a limited oral/CIFAR benchmark. This does not prove universal unfamiliar-image detection.
- Confidence below 75% or entropy above 85% returns **Uncertain / Needs Further Examination**. Unrelated inputs return **Unknown / Unsuitable image**, without class scores or fabricated Grad-CAM.
- Original, heatmap and supervised lesion estimate appear side by side. Attention overlays are separate from segmentation. Segmentation positive-mask Dice is only **0.4774**; it can highlight healthy tissue. All masks are explicitly experimental.
- Profile fields: name/email/language, birth date, phone, sex and medical history. Screenings preserve a patient snapshot, model version, images, quality, scores and timestamps.
- PDFs contain patient details, image, result/confidence, XAI/segmentation, quality, doctor review and disclaimer. Rejected/failed records have no prediction.
- Per-screening feedback and attributed doctor observations do not overwrite the AI result or enter training data.

Run `python manage.py setup_doctors`, then assign approved experts to **Doctors** in Django admin. Staff status alone is insufficient: `screening.review_screening` is required. Superusers have permission. Private doctor views and report downloads are audited.

## Languages

English, Kannada, Hindi, Marathi, Tamil, Telugu and Malayalam have offline catalogs for pages, forms, messages, camera/audio controls and PDFs. Selection persists in the profile/session. Patient-entered names/observations remain unchanged; scientific figures retain English metric/model terminology.

Translations are drafts generated locally using NLLB-200 distilled 600M (CC BY-NC 4.0), with selected manual corrections. Professional language/clinical review is still required. Patient images/text never go to a translation service. Runtime translation needs no network or translation model. For new public copy, update translation tags/sources, then run `scripts/finalize_ui.py` and `scripts/translate_ui.py`. Optional packages: `requirements-research.txt`.

## Verification

```powershell
.envapp\Scripts\python manage.py test screening
.envapp\Scripts\python scripts\verify_v2_browser.py
.envapp\Scripts\python scripts\screening_matrix.py
```

Browser verification requires the local server. It tests registration, profile, six language changes, simulated camera capture, real inference/explanations, doctor review, feedback, Kannada PDF, database persistence and 390/768/1440px layouts. Temporary test accounts are removed. Physical-device camera testing remains a deployment check.

The category matrix covers healthy, benign, malignant, blurry, dark, overexposed and unrelated images. Benign/malignant examples are training data: this is a functional check, **not an accuracy estimate**. Evidence is under ignored `test-results/`.

## Research reproduction

```powershell
.envapp\Scripts\python ml\download_dataset.py
.envapp\Scripts\python -m ml.fetch_research_data
.envapp\Scripts\python -m ml.prepare_v2
.envapp\Scripts\python -m ml.train_v2 --epochs 6 --run-name v3
```

Use a new run name to preserve deployed checkpoints. Measured v2 outputs are installed. `ml.evaluate_external` evaluates frozen v2 models; `ml.train_segmentation` and `ml.train_suitability` reproduce auxiliary models. `ml.fetch_object_reference` obtains checksum-identical CIFAR data from an academic mirror. External test results must not tune/reselect models. `scripts/model_report.py` regenerates charts/model card. Legacy weights remain for old screening references.

## Security and remaining setup

Django password hashing, CSRF, sessions and owner/reviewer authorization protect application records. `.env`, private files, databases and backups are ignored by Git/Docker. SQLite/media are not encrypted by this application; use OS/disk encryption and restricted filesystem access as needed. Production needs HTTPS, explicit hosts, a strong secret, shared throttling, backups/retention and monitoring. Inference is synchronous; caches/limits are process-local. No public deployment was performed.

Use `.env.example`. Set `PROJECT_TEAM` and `PROJECT_INSTITUTION` for About attribution; names were not invented. SMTP credentials remain environment variables; otherwise password-reset email is privately stored for testing. Existing videos were unavailable to inspect/redact; rotate credentials previously exposed there.

Run `python manage.py backup_data` with writes stopped. Backups need separate retention/deletion controls. Screening/account deletion cleans associated files, feedback and reviews.

See [coverage](docs/REQUIREMENTS.md), [architecture](docs/ARCHITECTURE.md) and [model card](artifacts/MODEL_CARD.md).
