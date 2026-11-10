function rep = run_dock_test(root)
%RUN_DOCK_TEST  사양표 한 장으로 Chart 를 만들고, 덤프를 뽑아, 사양표와 대조한다 — 파이프라인 한 바퀴.
%   실습용이라 model_edit(MCP) 대신 Stateflow API 로 직접 만든다. 회사 모델은 emit_ops/apply_ops 경로.
    if nargin < 1, root = fileparts(mfilename('fullpath')); end
    addpath('C:\Users\leeyj\matlab-work\_shared\harness');
    addpath('C:\Users\leeyj\matlab-work\_shared\harness\build');
    cd(root);
    specFile = fullfile(root, 'dock_사양.md');
    spec = read_spec(specFile);
    sc   = spec.charts(1);
    parts = strsplit(sc.chart, '/'); mdl = parts{1}; chartName = strjoin(parts(2:end), '/');

    % ── 1. 사양표 → 모델 ──────────────────────────────
    if bdIsLoaded(mdl), close_system(mdl, 0); end
    slx = fullfile(root, [mdl '.slx']);
    if isfile(slx), delete(slx); end
    new_system(mdl);
    add_block('sflib/Chart', [mdl '/' chartName]);
    ch = find(sfroot, '-isa', 'Stateflow.Chart', 'Path', [mdl '/' chartName]);
    if isfield(sc.props, 'Decomposition'), ch.Decomposition = sc.props.Decomposition; end

    % 인터페이스 → Chart Data
    for r = 2:size(spec.interface, 1)
        d = Stateflow.Data(ch);
        d.Name = spec.interface{r, 1};
        d.Scope = ternary(strcmp(spec.interface{r, 2}, '출력'), 'Output', 'Input');
        d.DataType = spec.interface{r, 3};
    end

    % State — 부모 먼저 만들어지도록 경로 길이 순
    [~, ord] = sort(cellfun(@(p) numel(strfind(p, '.')), {sc.states.path}));
    S = containers.Map();
    n = 0;
    for k = ord
        st = sc.states(k);
        dot = find(st.path == '.', 1, 'last');
        if isempty(dot), parent = ch; else, parent = S(st.path(1:dot-1)); end
        s = Stateflow.State(parent);
        lab = st.label; if isempty(lab), lab = st.path(dot+1:end); end
        s.LabelString = lab;
        s.Position = [40 + 200*mod(n, 3), 40 + 140*floor(n/3), 150, 80];   % 격자 배치
        n = n + 1;
        S(st.path) = s;
    end

    % Transition — 만든 뒤 실행순서를 따로 준다
    % 생성 순서가 곧 기본 실행순서이므로 (출발, 순서) 로 정렬해 만든다
    [~, tord] = sortrows([cellfun(@(s) find(strcmp({sc.states.path}, s), 1), {sc.transitions.src})', [sc.transitions.executionOrder]']);
    sc.transitions = sc.transitions(tord);
    T = cell(1, numel(sc.transitions));
    for k = 1:numel(sc.transitions)
        e = sc.transitions(k);
        t = Stateflow.Transition(ch);
        t.Source = S(e.src); t.Destination = S(e.dst);
        t.LabelString = e.label;
        T{k} = t;
    end
    for k = 1:numel(sc.transitions)
        o = sc.transitions(k).executionOrder;
        if ~isnan(o), try, T{k}.ExecutionOrder = o; catch, end, end
    end
    for k = 1:numel(sc.defaults)
        t = Stateflow.Transition(ch);
        t.Destination = S(sc.defaults(k).dst);
        t.DestinationOClock = 0;
        t.SourceEndpoint = t.DestinationEndpoint - [0 30];
        t.MidPoint = t.DestinationEndpoint - [0 15];
        t.LabelString = sc.defaults(k).label;
    end
    save_system(mdl, slx);
    fprintf('만듦: %s (State %d · 전이 %d · default %d)\n', slx, numel(sc.states), numel(sc.transitions), numel(sc.defaults));

    % ── 2. 덤프 → 전이표 → 사양표와 대조 ─────────────
    out = fullfile(root, '_덤프');
    emit_dump(mdl, out);
    emit_transtable(out);
    rep = compare_spec(specFile, out);
    fprintf('DOCK_TEST total=%d ok=%d → %s\n', rep.total, rep.ok, rep.out);
    close_system(mdl, 0);
end

function v = ternary(c, a, b)
    if c, v = a; else, v = b; end
end
