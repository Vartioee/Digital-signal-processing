clear; clc; close all;

imageFiles = {'studded_tire.jpeg', 'summer_tire.jpg'};

for i = 1:numel(imageFiles)

    % ---------- 1) Read & resize ----------
    I = imread(imageFiles{i});
    I = imresize(I, 0.5);   % optional scaling

    % ---------- 2) Convert to grayscale ----------
    % TODO: if image is RGB, convert using rgb2gray()
    if ndims(I) == 3
        Igray = rgb2gray(I);
    else
        Igray = I;
    end

    % ---------- 3) Create tire mask ----------
    % Hint: tire is darker than white background
    % tireMask = Igray < THRESHOLD;
    % TODO: fill holes and remove small objects

    tireThresh = 120; % adjust based on background/tire intensity (0..255 for uint8)
    tireMask = Igray < tireThresh;
    tireMask = imfill(tireMask, 'holes');
    tireMask = bwareaopen(tireMask, 5000); % remove small background noise (adjust to tire scale)

    % ---------- 4) Candidate studs ----------
    % Hint: studs are bright points INSIDE the tire
    % cand = (Igray > BRIGHT_THRESHOLD) & tireMask;
    % TODO: remove small noise, optional blur, fill holes
    Iblur = imgaussfilt(Igray, 0.1);

    brightThresh = 180; % adjust based on stud brightness (0..255)
    cand = (Iblur > brightThresh) & tireMask;
    cand = bwareaopen(cand, 2); % remove 1-2 px speckles
    cand = imfill(cand, 'holes');

    % ---------- 5) Connected components ----------
    % CC = bwconncomp(cand);
    % stats = regionprops(CC, 'Area', 'Perimeter', 'Eccentricity');
    CC = bwconncomp(cand);
    stats = regionprops(CC, 'Area', 'Perimeter', 'Eccentricity', 'PixelIdxList');

    % ---------- 6) Filter candidates ----------
    studMask = false(size(cand));
    studCount = 0;

    % Choose reasonable limits for your images:
    minA = 4;      % min area of a stud
    maxA = 120;    % max area of a stud
    minCirc = 0.6; % minimum circularity
    maxEcc = 0.85; % maximum eccentricity

    % TODO: loop over stats, apply filters, count valid studs

    for k = 1:numel(stats)
        area = stats(k).Area;
        perim = stats(k).Perimeter;
        ecc = stats(k).Eccentricity;

        % Guard against zero perimeter on tiny regions
        if perim > 0
            circ = 4 * pi * area / (perim^2);
        else
            circ = 0;
        end

        if area >= minA && area <= maxA && circ >= minCirc && ecc <= maxEcc
            studMask(stats(k).PixelIdxList) = true;
            studCount = studCount + 1;
        end
    end

    % ---------- 7) Decision rule ----------

    tireArea = sum(tireMask(:));
    studDensity = studCount / max(tireArea, 1); % studs per pixel

    % Combine count and density so image size/resolution is less brittle
    isStudded = (studCount >= 10) && (studDensity > 1e-4);
    
    % ---------- 8) Visualization ----------
    figure;
    subplot(1,3,1);
    imshow(I); title(sprintf('Input: %s', imageFiles{i}), 'Interpreter','none');

    subplot(1,3,2);
    imshow(cand); title('Candidate studs (binary)');

    subplot(1,3,3);
    imshow(I); hold on;
    visboundaries(studMask, 'LineWidth', 0.7);

    if isStudded
        title(sprintf('STUDDED TIRE (studs: %d)', studCount));
    else
        title(sprintf('NON-STUDDED TIRE (studs: %d)', studCount));
    end

end