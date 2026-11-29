mat = [22250362 22251336 22252624 22250359];
D = mod(mat,100);
C = mod(mat,1000);
p = arrayfun(@(i) sum(C(i:end))/sum(D(i:end)),1:numel(mat));
JL = sum(C)/(80*sum(D));
