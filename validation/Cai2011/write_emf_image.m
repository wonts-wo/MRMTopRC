function write_emf_image(fname, img, height_mm)
% WRITE_EMF_IMAGE  Enhanced metafile (EMF) that holds one RGB image.
%   write_emf_image(fname, img, height_mm) stores the uint8 image img
%   (h x w x 3) pixel by pixel as a device-independent bitmap and gives the
%   picture a natural height of height_mm (the width follows from w/h).
%   exportgraphics and print resample an image to the screen resolution when
%   they write an EMF, which blurs an element-wise layout, so the file is
%   written directly: header, stretch mode, one StretchDIBits record, end.
assert(isa(img,'uint8') && ndims(img) == 3 && size(img,3) == 3, 'img must be uint8, h x w x 3');
[h, w, ~] = size(img);

% pixel data, bottom-up rows padded to 4 bytes (8 bit with a colour table if 256 colours suffice)
[pal, ~, idx] = unique(reshape(img, [], 3), 'rows');
if size(pal,1) <= 256
    bpp = 8;  ncol = 256;
    tbl = zeros(256, 4, 'uint8');  tbl(1:size(pal,1), 1:3) = pal(:, [3 2 1]);      % blue, green, red, 0
    D = zeros(h, 4*ceil(w/4), 'uint8');  D(:, 1:w) = reshape(uint8(idx-1), h, w);
else
    bpp = 24; ncol = 0;  tbl = zeros(0, 4, 'uint8');
    D = zeros(h, 4*ceil(3*w/4), 'uint8');
    D(:, 1:3:3*w) = img(:,:,3);  D(:, 2:3:3*w) = img(:,:,2);  D(:, 3:3:3*w) = img(:,:,1);
end
bits = reshape(flipud(D)', [], 1);

% reference device: 100*h pixels on 100*height_mm millimetres, so that one image pixel is one device unit
dev = 100*h;  mm = round(100*height_mm);
frame = [0 0 round(w*mm/h) mm];                    % natural size in 0.01 mm
cbBmi = 40 + 4*ncol;  nStretch = 80 + cbBmi + numel(bits);
nBytes = 88 + 12 + 16 + nStretch + 20;

fid = fopen(fname, 'w', 'ieee-le');  assert(fid > 0, 'cannot open %s', fname);
c = onCleanup(@() fclose(fid));
u32 = @(v) fwrite(fid, v, 'uint32');  i32 = @(v) fwrite(fid, v, 'int32');  u16 = @(v) fwrite(fid, v, 'uint16');
% EMR_HEADER
u32([1 88]);  i32([0 0 w-1 h-1]);  i32(frame);
u32([hex2dec('464D4520') hex2dec('10000') nBytes 5]);  u16([1 0]);  u32([0 0 0]);
i32([dev dev]);  i32([mm mm]);
% EMR_SETSTRETCHBLTMODE (HALFTONE) and EMR_SETBRUSHORGEX
u32([21 12 4]);
u32([13 16]);  i32([0 0]);
% EMR_STRETCHDIBITS
u32([81 nStretch]);  i32([0 0 w-1 h-1]);
i32([0 0 0 0 w h]);                                % xDest yDest xSrc ySrc cxSrc cySrc
u32([80 cbBmi 80+cbBmi numel(bits) 0 hex2dec('00CC0020')]);   % offsets, DIB_RGB_COLORS, SRCCOPY
i32([w h]);                                        % cxDest cyDest
u32(40);  i32([w h]);  u16([1 bpp]);  u32([0 numel(bits)]);
i32(round(1000*h/height_mm)*[1 1]);  u32([ncol 0]);
fwrite(fid, tbl', 'uint8');  fwrite(fid, bits, 'uint8');
% EMR_EOF
u32([14 20 0 16 20]);
end
