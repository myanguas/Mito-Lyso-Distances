# FIJI Mitochondria–Lysosome Distance Analysis Macro

This repository contains a FIJI/ImageJ macro for measuring the distance between lysosomes and mitochondria in two-channel fluorescence microscopy images.

The macro detects mitochondria from Channel 1, detects lysosomes from Channel 2, and calculates the distance from each lysosome centroid to the nearest mitochondrial signal using a mitochondrial distance map.
**For Educational Purposes Only**

---

## Requirements

- FIJI/ImageJ
- A calibrated multichannel microscopy image
- At least two channels
- Square pixels
- A writable image directory

The image must be calibrated in physical units, such as micrometres. If the image is not calibrated, the macro stops automatically to avoid reporting distances in pixels instead of real units.

---

## Segmentation method

### Mitochondria

Mitochondria are segmented from Channel 1 using:

1. Gaussian blur
2. Otsu automatic thresholding
3. Binary mask conversion
4. Distance Map generation

The mitochondrial distance map is then used to estimate how far each lysosome centroid is from the nearest mitochondrial signal.

### Lysosomes

Lysosomes are segmented from Channel 2 using:

1. Gaussian blur
2. Otsu automatic thresholding
3. Binary mask conversion
4. Inversion
5. Watershed separation
6. Particle analysis

The centroid of each detected lysosome is then used for distance measurement.

---

## Output

This file is saved automatically in the same folder as the original image.

Each analysed image is added as a new column in the CSV file. The first row contains the image name, and the following rows contain the measured distances for each detected lysosome.

---
## How to run the macro

1. Open FIJI/ImageJ.
2. Open a calibrated two-channel microscopy image.
3. Make sure:
   - Channel 1 contains mitochondria.
   - Channel 2 contains lysosomes.
   - The image has correct pixel size metadata.
4. Run the macro from:
5. Select the `.ijm` macro file.
6. The macro will process the image and save the CSV file automatically.
---

## Important notes

- Distances are measured from lysosome centroids, not from lysosome borders.
- Mitochondria are treated as a binary mask for distance-map calculation.
- The distance value corresponds to the distance from each lysosome centroid to the nearest mitochondrial mask pixel.
- The macro assumes square pixels.
- The macro appends new image results to the same CSV file.


---

## Disclaimer

 Segmentation parameters should be validated for each microscopy dataset before interpreting the resulting mitochondria–lysosome distance measurements biologically.
