function ok = test()

% Element and attribute names that are not valid MATLAB field names

longName = repmat('a',1,namelengthmax+10);
% ö embedded as UTF-8 bytes (Octave's unicode2native cannot convert a
% Latin-1 char array to UTF-8)
xml = ['<r><Gr' char([195 182]) 'sse ' longName '="2">1</Gr' char([195 182]) 'sse><x-y.z>3</x-y.z></r>'];
fileName = [tempname '.xml'];
writexml(xml,fileName);
cleanup = onCleanup(@()delete(fileName));

s = runprivate('xml2struct',fileName);

ok = strcmp(s.r.Gr_sse.Text,'1') && ...
     strcmp(s.r.Gr_sse.Attributes.(longName(1:namelengthmax)),'2') && ...
     strcmp(s.r.x_dash_y_dot_z.Text,'3');

end

%-------------------------------------------------------------------------------
function writexml(xml,fileName)
% Write the XML as raw bytes; the ö in the tag name is already UTF-8
% encoded in the xml string.
fid = fopen(fileName,'w');
fwrite(fid,uint8(xml));
fclose(fid);
end
