% 1. Load image and create reproducible noisy version
I = imread('cameraman.tif');
rng(42);
In = imnoise(I, 'gaussian', 0, 0.01);

% 2. Apply detectors to the clean image
Is  = imgaussfilt(I, 1);
E1  = edge(Is, 'sobel');            % Sobel on Gaussian-smoothed (sigma = 1)
E2  = edge(I, 'canny', [], 1);      % Canny with default thresholds, sigma = 1
E3  = edge(I, 'canny', [], 3);      % Canny with default thresholds, sigma = 3

% 3. Apply detectors to the noisy image
Ins = imgaussfilt(In, 1);
En1 = edge(Ins, 'sobel');           % Sobel on Gaussian-smoothed noisy image
En2 = edge(In, 'canny', [], 1);     % Canny with default thresholds, sigma = 1
En3 = edge(In, 'canny', [], 3);     % Canny with default thresholds, sigma = 3

% 4. Display all six edge maps in one figure and save as image
figure;
subplot(2,3,1), imshow(E1),  title(sprintf('Clean: Sobel (nnz=%d)', nnz(E1)));
subplot(2,3,2), imshow(E2),  title(sprintf('Clean: Canny \\sigma=1 (nnz=%d)', nnz(E2)));
subplot(2,3,3), imshow(E3),  title(sprintf('Clean: Canny \\sigma=3 (nnz=%d)', nnz(E3)));
subplot(2,3,4), imshow(En1), title(sprintf('Noisy: Sobel (nnz=%d)', nnz(En1)));
subplot(2,3,5), imshow(En2), title(sprintf('Noisy: Canny \\sigma=1 (nnz=%d)', nnz(En2)));
subplot(2,3,6), imshow(En3), title(sprintf('Noisy: Canny \\sigma=3 (nnz=%d)', nnz(En3)));

exportgraphics(gcf, 'edge_comparison.png', 'Resolution', 300);

% 5. Report number of edge pixels in the Command Window
fprintf('Clean - Sobel: %d | Canny (s=1): %d | Canny (s=3): %d\n', nnz(E1), nnz(E2), nnz(E3));
fprintf('Noisy - Sobel: %d | Canny (s=1): %d | Canny (s=3): %d\n', nnz(En1), nnz(En2), nnz(En3));