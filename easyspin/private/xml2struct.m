% xml2struct       Convert XML file into a MATLAB structure
%
%     s = xml2struct(fileName)
%
%  Input:
%     fileName    file name of XML file (extension .xml can be omitted)
%
%  Output:
%     s           A hierarchical MATLAB structure representing the XML tree
%
%  A file containing:
%    <XMLname attrib1="Some value">
%      <Element>Some text</Element>
%      <Data attrib2="2">Some more text</Data>
%      <Data attrib3="8.3" attrib4="1">Even more text</Data>
%    </XMLname>
%
%  will produce:
%     s.XMLname.Attributes.attrib1 = 'Some value';
%     s.XMLname.Element.Text = 'Some text';
%     s.XMLname.Data{1}.Attributes.attrib2 = '2';
%     s.XMLname.Data{1}.Text = 'Some more text';
%     s.XMLname.Data{2}.Attributes.attrib3 = '8.3';
%     s.XMLname.Data{2}.Attributes.attrib4 = '1';
%     s.XMLname.Data{2}.Text = 'Even more text';
%
%  All values are char row vectors. An element that occurs once is a struct,
%  an element that occurs several times is a cell array of structs.
%
%  Text, CDATA, and comment content of an element is stored in the fields
%  Text, CDATA, and Comment, respectively, alongside any child elements.
%  Whitespace-only content is omitted. Processing instructions are skipped.
%
%  In element and attribute names, the following characters are substituted:
%   '-'     '_dash_'
%   ':'     '_colon_'
%   '.'     '_dot_'
%  Any remaining characters not allowed in MATLAB field names are replaced
%  by '_', and names are truncated to namelengthmax.
%
%  The file is parsed with the MATLAB DOM API (matlab.io.xml.dom, R2021a and
%  later), which does not require Java. Under Octave, a built-in regexp-based
%  parser is used instead. Files with a DOCTYPE declaration are rejected, as
%  a protection against XXE attacks.

% Written by W. Falkena, ASTI, TUDelft, 21-08-2010
% Attribute parsing speed increased by 40% by A. Wanner, 14-6-2011
% Added CDATA support by I. Smirnov, 20-3-2012
%
% Modified by X. Mo, University of Wisconsin, 12-5-2012
% Modified by Stefan Stoll, University of Washington, Feb 2018, Sep 2026

function s = xml2struct(fileName)

if nargin < 1
  help(mfilename);
  return
end

fileName = char(fileName);

% Check for existence, add .xml extension if omitted
if is_octave
  hasXmlExt = ~isempty(regexpi(fileName,'\.xml$','once'));
else
  hasXmlExt = endsWith(fileName,'.xml','IgnoreCase',true);
end
if ~isfile(fileName) && ~hasXmlExt
  fileName = [fileName '.xml'];
end
if ~isfile(fileName)
  error('The file %s could not be found.',fileName);
end

if is_octave
  s = xmlparseOctave(fileName);
  return
end

% Read the xml file
xDoc = parseFile(matlab.io.xml.dom.Parser,fileName);

% Parse xDoc into a MATLAB structure
s = parseChildNodes(xDoc);

end

% ----- Subfunction parseChildNodes -----
function [children,text] = parseChildNodes(theNode)
% Recurse over node children. Returns child elements in children, and
% text, CDATA, and comment content in text.

children = struct;
text = struct;
if ~hasChildNodes(theNode)
  return
end

childNodes = getChildNodes(theNode);
for count = 1:getLength(childNodes)
  theChild = item(childNodes,count-1);

  if isa(theChild,'matlab.io.xml.dom.Element')
    name = validName(getNodeName(theChild));
    element = parseElement(theChild);
    % XML allows the same element to occur multiple times,
    % put each occurrence in a different cell
    if isfield(children,name)
      if ~iscell(children.(name))
        children.(name) = {children.(name)};
      end
      children.(name){end+1} = element;
    else
      children.(name) = element;
    end
    continue
  end

  % CDATASection is a subclass of Text, so it has to be checked first
  if isa(theChild,'matlab.io.xml.dom.CDATASection')
    textfield = 'CDATA';
  elseif isa(theChild,'matlab.io.xml.dom.Text')
    textfield = 'Text';
  elseif isa(theChild,'matlab.io.xml.dom.Comment')
    textfield = 'Comment';
  else
    continue % skip processing instructions etc.
  end

  str = rowchar(getTextContent(theChild));
  if all(isspace(str)), continue; end
  if isfield(text,textfield)
    % <element>Text <!--Comment--> More text</element>: append the text
    text.(textfield) = [text.(textfield) str];
  else
    text.(textfield) = str;
  end

end

end

% ----- Subfunction parseElement -----
function element = parseElement(theNode)
% Create structure of element: child elements, text, and attributes.

[element,text] = parseChildNodes(theNode);

% Add text content alongside child elements
textfields = fieldnames(text);
for k = 1:numel(textfields)
  element.(textfields{k}) = text.(textfields{k});
end

% Store the (possibly whitespace-only) text of elements without other content
if isempty(fieldnames(element))
  element.Text = rowchar(getTextContent(theNode));
end

attributes = parseAttributes(theNode);
if ~isempty(fieldnames(attributes))
  element.Attributes = attributes;
end

end

% ----- Subfunction parseAttributes -----
function attributes = parseAttributes(theNode)
% Create attributes structure.

attributes = struct;
if hasAttributes(theNode)
  theAttributes = getAttributes(theNode);
  for count = 1:getLength(theAttributes)
    attrib = item(theAttributes,count-1);
    attributes.(validName(getName(attrib))) = rowchar(getValue(attrib));
  end
end

end

% ----- Subfunction validName -----
function name = validName(name)
% Convert XML name to valid MATLAB field name.

name = char(name);
name = strrep(name, '-', '_dash_');
name = strrep(name, ':', '_colon_');
name = strrep(name, '.', '_dot_');
name = matlab.lang.makeValidName(name);
name = name(1:min(end,namelengthmax));

end

% ----- Subfunction rowchar -----
function str = rowchar(str)
% Convert to char row vector (also for empty strings).
str = reshape(char(str),1,[]);
end

% ----- Octave regexp-based parser ------------------------------------------
% The following subfunctions replicate the structure produced by the MATLAB
% DOM parser above, without any external dependencies.

function s = xmlparseOctave(fileName)

fid = fopen(fileName,'r');
if fid<0
  error('The file %s could not be opened.',fileName);
end
bytes = fread(fid,inf,'uint8')';
fclose(fid);

% Decode using the encoding declared in the XML declaration, if any.
% Octave's native2unicode errors on invalid UTF-8 byte sequences (MATLAB
% does not), so fall back to ISO-8859-1 in that case.
try
  str = native2unicode(bytes,'UTF-8');
catch
  str = native2unicode(bytes,'ISO-8859-1');
end
decl = regexp(str,'(?s)<\?xml.*?\?>','match','once');
if ~isempty(decl)
  enc = regexp(decl,'encoding\s*=\s*"([^"]*)"','tokens','once');
  if isempty(enc)
    enc = regexp(decl,'encoding\s*=\s*''([^'']*)''','tokens','once');
  end
  if ~isempty(enc)
    str = native2unicode(bytes,enc{1});
  end
end

% If the content is not valid UTF-8 (e.g. Latin-1 encoded files without
% encoding declaration), re-decode byte-by-byte as ISO-8859-1.
try
  regexp(str,'.');  % validates the string encoding
catch
  str = native2unicode(bytes,'ISO-8859-1');
end

if ~isempty(regexp(str,'<!DOCTYPE','once'))
  error('XML files with a DOCTYPE declaration are not supported.');
end

% Tokenize: CDATA sections, comments, processing instructions, and tags.
% Text between tags is returned in the split output.
pat = '(?s)<!\[CDATA\[.*?\]\]>|(?s)<!--.*?-->|(?s)<\?.*?\?>|</[^>]*>|<[^>]*>';
[toks,txts] = regexp(str,pat,'match','split');

n = numel(toks);
T = struct('type',{},'name',{},'attrs',{},'content',{});
for k = 1:n
  if ~isempty(txts{k})
    txtTok = struct();
    txtTok.type = 'text';
    txtTok.name = '';
    txtTok.attrs = cell(0,2);
    txtTok.content = txts{k};
    T(end+1) = txtTok; %#ok<AGROW>
  end
  thisTok = classifyToken(toks{k});
  if ~isempty(thisTok.type)
    T(end+1) = thisTok; %#ok<AGROW>
  end
end
if ~isempty(txts{n+1})
  txtTok = struct();
  txtTok.type = 'text';
  txtTok.name = '';
  txtTok.attrs = cell(0,2);
  txtTok.content = txts{n+1};
  T(end+1) = txtTok; %#ok<AGROW>
end

[children,~,rawtext,pos] = buildTreeOctave(T,1,'');
if pos<=numel(T)
  error('Malformed XML file: unbalanced tags.');
end
s = children;

end

% ----- Subfunction classifyToken -----
function t = classifyToken(tok)
% Classify a tag-like token. Returns [] for tokens to skip (declaration, PI).

t = struct();
t.type = '';
t.name = '';
t.attrs = cell(0,2);
t.content = '';

if strncmpi(tok,'<?xml',5) || strncmp(tok,'<?',2)
  return  % XML declaration or processing instruction: skip
elseif strncmp(tok,'<!--',4)
  t.type = 'comment';
  t.content = tok(5:end-3);
elseif strncmpi(tok,'<![CDATA[',9)
  t.type = 'cdata';
  t.content = tok(10:end-3);
elseif strncmp(tok,'</',2)
  t.type = 'close';
  t.name = regexprep(tok(3:end-1),'\s','');
else
  m = regexp(tok,'^<\s*([^\s/>]+)(.*)>$','tokens','once');
  if isempty(m)
    error('Malformed XML tag: %s',tok);
  end
  t.name = m{1};
  rest = m{2};
  if ~isempty(regexp(rest,'/\s*$','once'))
    t.type = 'selfclose';
    rest = regexprep(rest,'/\s*$','');
  else
    t.type = 'open';
  end
  t.attrs = parseAttributesOctave(rest);
end

end

% ----- Subfunction parseAttributesOctave -----
function attrs = parseAttributesOctave(str)
% Parse attribute name/value pairs. attrs is an Nx2 cell array.

attrs = cell(0,2);
m = regexp(str,'([A-Za-z_:][^=\s]*)\s*=\s*(?:"([^"]*)"|''([^'']*)'')','tokens');
for k = 1:numel(m)
  r = m{k};
  % Octave omits non-participating groups; MATLAB pads them with []
  if numel(r)>=3 && ischar(r{3}), value = r{3}; else value = r{2}; end
  attrs(end+1,:) = {r{1},value}; %#ok<AGROW>
end

end

% ----- Subfunction buildTreeOctave -----
function [children,textstruct,rawtext,pos] = buildTreeOctave(T,pos,stopName)
% Recursively build the structure tree from the token array T, starting at
% index pos, until the close tag stopName is consumed (or the end for the
% root level). Returns child element structs, the raw text content of this
% level, and the position after the last consumed token.

children = struct;
textstruct = struct;
rawtext = '';

while pos<=numel(T)
  t = T(pos);
  switch t.type
    case 'text'
      rawtext = [rawtext t.content]; %#ok<AGROW>
      str = decodeEntities(t.content);
      if ~all(isspace(str))
        textstruct = appendText(textstruct,'Text',str);
      end
      pos = pos+1;
    case 'cdata'
      rawtext = [rawtext t.content]; %#ok<AGROW>
      if ~all(isspace(t.content))
        textstruct = appendText(textstruct,'CDATA',t.content);
      end
      pos = pos+1;
    case 'comment'
      textstruct = appendText(textstruct,'Comment',t.content);
      pos = pos+1;
    case 'open'
      [kids,kidsText,kidsrawtext,pos] = buildTreeOctave(T,pos+1,t.name);
      element = makeElementOctave(t,kids,kidsText,kidsrawtext);
      children = addElement(children,validNameOctave(t.name),element);
      pos = pos+1;
    case 'selfclose'
      element = makeElementOctave(t,struct,struct,'');
      children = addElement(children,validNameOctave(t.name),element);
      pos = pos+1;
    case 'close'
      if strcmp(t.name,stopName)
        return
      else
        error('Malformed XML file: unexpected closing tag <%s>.',t.name);
      end
  end
end

if ~isempty(stopName)
  error('Malformed XML file: missing closing tag <%s>.',stopName);
end

end

% ----- Subfunction makeElementOctave -----
function element = makeElementOctave(t,kids,textstruct,rawtext)
% Assemble an element struct from its children, text content, and attributes.

element = kids;

textfields = fieldnames(textstruct);
for k = 1:numel(textfields)
  element.(textfields{k}) = textstruct.(textfields{k});
end

% Store the (possibly whitespace-only) text of elements without other content
if isempty(fieldnames(element))
  element.Text = rowchar(rawtext);
end

if ~isempty(t.attrs)
  attributes = struct;
  for k = 1:size(t.attrs,1)
    attributes.(validNameOctave(t.attrs{k,1})) = rowchar(decodeEntities(t.attrs{k,2}));
  end
  % The MATLAB DOM parser returns attributes in alphabetical order
  attributes = orderfields(attributes);
  element.Attributes = attributes;
end

end

% ----- Subfunction appendText -----
function s = appendText(s,textfield,str)
% Append text content to a text field, like the MATLAB DOM parser does.

if isfield(s,textfield)
  s.(textfield) = [s.(textfield) str];
else
  s.(textfield) = str;
end

end

% ----- Subfunction addElement -----
function children = addElement(children,name,element)
% Add an element to the children struct, as cell array for repeats.

if isfield(children,name)
  if ~iscell(children.(name))
    children.(name) = {children.(name)};
  end
  children.(name){end+1} = element;
else
  children.(name) = element;
end

end

% ----- Subfunction decodeEntities -----
function str = decodeEntities(str)
% Decode the XML entities supported by the MATLAB DOM parser.

m = regexp(str,'&#x([0-9A-Fa-f]+);','tokens');
for k = 1:numel(m)
  str = strrep(str,['&#x' m{k}{1} ';'],char(hex2dec(m{k}{1})));
end
m = regexp(str,'&#([0-9]+);','tokens');
for k = 1:numel(m)
  str = strrep(str,['&#' m{k}{1} ';'],char(str2double(m{k}{1})));
end
str = strrep(str,'&lt;','<');
str = strrep(str,'&gt;','>');
str = strrep(str,'&quot;','"');
str = strrep(str,'&apos;','''');
str = strrep(str,'&amp;','&');

end

% ----- Subfunction validNameOctave -----
function name = validNameOctave(name)
% Convert XML name to valid struct field name (same rules as validName).

name = char(name);
name = strrep(name,'-','_dash_');
name = strrep(name,':','_colon_');
name = strrep(name,'.','_dot_');
name = regexprep(name,'[^A-Za-z0-9_]','_');
if isempty(name)
  name = 'x';
end
if ~isempty(regexp(name(1),'\d','once'))
  name = ['x' name];
end
name = name(1:min(end,namelengthmax));

end
