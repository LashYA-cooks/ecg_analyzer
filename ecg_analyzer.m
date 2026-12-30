img = imread('ecg_strip.jpg');          % colour photo, straight and evenly lit
img = rot90(img);    % use rot90(img,-1) to turn the other way
image(img), axis image

title('Click top-left, then bottom-right of the rhythm strip')
[x, y] = ginput(2);
x = round(x); y = round(y);
strip = img(y(1):y(2), x(1):x(2), :);

image(strip), axis image
title('Click left and right edges of 5 BIG squares')
[xs, ~] = ginput(2);
pxPerSec = abs(diff(xs));               % 5 big squares = 1 s at 25 mm/s

dark = strip(:,:,1) < 70;
figure
imagesc(~dark), colormap gray, axis image
title('Should show ONLY the ECG line')
trace = nan(1, size(dark,2));
for c = 1:size(dark,2)
    r = find(dark(:,c));
    if ~isempty(r)
        trace(c) = median(r);
    end
end
trace = fillmissing(trace, 'linear', 'EndValues', 'nearest');

sig = median(trace) - trace;            % flip so spikes point up
sig = movmedian(sig, 3);    % removes very narrow glitches
t = (0:numel(sig)-1) / pxPerSec;

peaks = islocalmax(sig, 'SamplePoints', t, 'MinSeparation', 0.4, ...
    'MinProminence', 0.5*(max(sig) - min(sig)));

bpm = 60 / mean(diff(t(peaks)));

figure
plot(t, sig), hold on
plot(t(peaks), sig(peaks), 'ro')
xlabel('Time (s)'), ylabel('Height (pixels)')
title(sprintf('Heart rate: %.0f bpm', bpm))
