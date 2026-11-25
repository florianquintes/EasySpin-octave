function benchmerge(outFile,varargin)
% benchmerge  Merge multiple benchmark result files into one
%
%   benchmerge(outFile,file1,file2,...)
%
%   Concatenates the data rows of all result files (CSV files written by
%   benchrun) into a single CSV file outFile. This is used to combine the
%   partial result files produced by benchparallel.
%
%   See also benchrun, benchcompare, benchparallel.

if nargin<2
  error('At least one input result file is required.');
end

fid = fopen(outFile,'w');
if fid<0
  error('Cannot open %s for writing.',outFile);
end
cleanup = onCleanup(@()fclose(fid)); %#ok<NASGU>

headerWritten = false;
nRows = 0;
for k = 1:nargin-1
  file = varargin{k};
  fidIn = fopen(file,'r');
  if fidIn<0
    error('Cannot open %s.',file);
  end
  while true
    line = fgetl(fidIn);
    if ~ischar(line), break; end
    if isempty(line), continue; end
    if ~headerWritten
      fprintf(fid,'%s\n',line);
      headerWritten = true;
    elseif line(1)~='t'  % skip header rows of subsequent files
      fprintf(fid,'%s\n',line);
      nRows = nRows+1;
    end
  end
  fclose(fidIn);
end
fprintf('benchmerge: wrote %d rows to %s\n',nRows,outFile);

end
