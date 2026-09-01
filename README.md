# Softrend Render Helpers

Small Bash scripts for checking, cropping, compositing, and mirroring product render PNGs on macOS.

## Folder Layout

Put source image folders next to the scripts:

```text
render/
  Stig/
    S70-S35_Sabato_14-Sterling_cloth_front.png
    S70-S35_Sabato_14-Sterling_cloth_side.png
    S70-S35_legs_Wood_legs_front.png
  processed/
    Stig/
    Stig_composite/
  check_missing
  process_images
  create_composites
  create_mirrors
  render_common.sh
```

Generated files go under `processed/`.

## Requirements

Install ImageMagick:

```bash
brew install imagemagick
```

The scripts prefer `magick` and fall back to `convert` if needed.

## Workflow

Check source image completeness:

```bash
./check_missing Stig
```

Crop source images into `processed/Stig`:

```bash
./process_images Stig
```

Create cloth and leg composites into `processed/Stig_composite`:

```bash
./create_composites Stig
```

Create mirrored variants for products with mirror rules:

```bash
./create_mirrors ProductName
```

Run a script for all product source folders:

```bash
./check_missing all
./process_images all
./create_composites all
./create_mirrors all
```

`all` skips `processed`, `output`, `v0*`, `*_legs`, `*_composite`, and `Comp`.

## Safe Runs

By default, writing scripts skip existing output files.

Preview changes without writing files:

```bash
./process_images Stig --dry-run
./create_composites Stig --dry-run
./create_mirrors Stig --dry-run
```

Overwrite existing output files:

```bash
./process_images Stig --force
./create_composites Stig --force
./create_mirrors Stig --force
```

Preview what would be overwritten:

```bash
./process_images Stig --dry-run --force
```

## Help

Each script has built-in help:

```bash
./process_images -h
```
