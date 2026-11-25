function ok = test()
esPath = fileparts(which('sop'));
fname = [esPath filesep 'functionSignatures.json'];

if exist('validateFunctionSignaturesJSON','file')
  T = validateFunctionSignaturesJSON(fname);
  ok = isempty(T);
else
  % Octave has no validateFunctionSignaturesJSON. Check that the file is
  % valid JSON and has a struct with function-name fields at top level.
  fid = fopen(fname);
  str = char(fread(fid,Inf)');
  fclose(fid);
  val = jsondecode(str);
  ok = isstruct(val) && ~isempty(fieldnames(val));
end
