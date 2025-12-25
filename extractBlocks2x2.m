function blocks = extractBlocks2x2(img)

[H,W] = size(img);
blocks = zeros((H/2)*(W/2),4);

idx = 1;
for i = 1:2:H-1
    for j = 1:2:W-1
        block = img(i:i+1, j:j+1);
        blocks(idx,:) = block(:)';
        idx = idx + 1;
    end
end

end
