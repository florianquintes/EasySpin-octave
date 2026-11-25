function ok = test()

docEntry = easyspin('doc');
ref = char("index.html");
ok = docEntry(end-numel(ref)+1:end)==ref;
