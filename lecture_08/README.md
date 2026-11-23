# Edge Detection Analysis

This analysis compares Sobel edge detection and Canny edge detection on the clean and Gaussian-noisy versions of `cameraman.tif`.

## 1. How did sigma and smoothing affect false edges?

Gaussian noise creates small, random intensity changes across the image. Edge detectors calculate local intensity gradients, so they can mistake these changes for real edges.

For Sobel, I smoothed both images with `imgaussfilt(..., 1)` before applying the detector. The smoothing averages nearby pixels and reduces isolated noise gradients. It does not remove all noise, however, and Sobel can still produce thick or broken edge fragments.

For Canny, the sigma value controls the Gaussian smoothing inside the detector:

- Canny with $\sigma = 1$ preserves fine detail, but it does not smooth the Gaussian noise strongly enough. It produced many false edges, especially across flat areas such as the sky.
- Canny with $\sigma = 3$ blurs random fluctuations more effectively. It produced fewer false edges and clearer major contours, but thin or low-contrast details could become blurred or disappear.

## 2. Where was an edge lost or invented?

The most noticeable false edges appeared in the sky of the noisy image. Canny with $\sigma = 1$ found many random contours in this uniform region even though no physical object boundary is present there.

Smoothing and Canny with $\sigma = 3$ could cause false negatives. Thin features such as the tripod struts, coat texture, and distant building details were more likely to be blurred together with the background. Their gradient became too weak for the detector to keep.

![Edge detection comparison](edge_comparison.png)

## 3. Why is edge-pixel count alone not enough to evaluate an edge detector?

The `nnz` result gives the number of edge pixels, but it does not indicate whether those pixels correspond to real edges.

A high count may mean that a detector found many true boundaries, or it may mean that noise created many false positives. The count also does not show whether edges are correctly located, continuous, or one pixel wide.

Two edge maps can have the same `nnz` value while one accurately traces the object and the other misses boundaries or marks noise. A better evaluation would compare the detected edge map with a ground truth map using precision, recall, F1-score, or Pratt's Figure of Merit.
