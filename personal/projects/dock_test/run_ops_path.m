function out = run_ops_path(mode)
%RUN_OPS_PATH  회사 모델 경로를 실습 모델로 끝까지: 뼈대 → emit_ops → apply_ops(Dry·실제) → [MCP model_edit] → 덤프 → 대조
%   run_ops_path('plan')    뼈대 dock_ops.slx(빈 Chart + Data) 저장 → ops.json → apply_ops Dry → apply_ops 실제(관문) → ops 를 model_edit 형식으로 출력
%   run_ops_path('verify')  model_edit 적용 뒤: 덤프 → 전이표 → compare_spec → applied:true
    root = fileparts(mfilename('fullpath'));
    addpath('C:\Users\leeyj\matlab-work\_shared\harness');
    addpath('C:\Users\leeyj\matlab-work\_shared\harness\build');
    cd(root);
    specFile = fullfile(root, 'dock_ops_사양.md');
    opsFile  = fullfile(root, '_덤프', 'ops.json');
    spec = read_spec(specFile);
    sc = spec.charts(1);
    parts = strsplit(sc.chart, '/'); mdl = parts{1}; chartName = parts{2};
    slx = fullfile(root, [mdl '.slx']);

    switch mode
    case 'plan'
        % ── 뼈대: 모델 + 빈 Chart + 인터페이스 Data (emit_ops 는 State·Transition 만 다룬다) ──
        if bdIsLoaded(mdl), close_system(mdl, 0); end
        if isfile(slx), delete(slx); end
        new_system(mdl);
        add_block('sflib/Chart', [mdl '/' chartName]);
        ch = find(sfroot, '-isa', 'Stateflow.Chart', 'Path', [mdl '/' chartName]);
        for r = 2:size(spec.interface, 1)
            d = Stateflow.Data(ch); d.Name = spec.interface{r,1};
            if strcmp(spec.interface{r,2}, '출력'), d.Scope = 'Output'; else, d.Scope = 'Input'; end
            d.DataType = spec.interface{r,3};
        end
        save_system(mdl, slx); close_system(mdl, 0);
        fprintf('뼈대 저장: %s (빈 Chart + Data %d)\n', slx, size(spec.interface,1)-1);

        % ── 사양표 → emit_ops 입력 ────────────────────
        s = struct('chart', sc.chart, 'scope', sc.chart, 'note', '실습: 회사 모델 경로(emit_ops→apply_ops→model_edit) 첫 실행');
        st = struct('name', {}, 'label', {}, 'parent', {});
        for k = 1:numel(sc.states)
            p = sc.states(k).path; dot = find(p == '.', 1, 'last');
            if isempty(dot), nm = p; parent = ''; else, nm = p(dot+1:end); parent = [sc.chart '/' strrep(p(1:dot-1), '.', '/')]; end
            st(end+1) = struct('name', nm, 'label', sc.states(k).label, 'parent', parent); %#ok<AGROW>
        end
        tr = struct('src', {}, 'dst', {}, 'label', {}, 'executionOrder', {});
        for k = 1:numel(sc.defaults)
            tr(end+1) = struct('src', '', 'dst', sc.defaults(k).dst, 'label', sc.defaults(k).label, 'executionOrder', NaN); %#ok<AGROW>
        end
        for k = 1:numel(sc.transitions)
            e = sc.transitions(k);
            tr(end+1) = struct('src', e.src, 'dst', e.dst, 'label', e.label, 'executionOrder', e.executionOrder); %#ok<AGROW>
        end
        s.states = st; s.transitions = tr;
        emit_ops(s, opsFile);
        r1 = apply_ops(opsFile, 'Dry', true);
        r2 = apply_ops(opsFile);
        out = struct('dry_ok', r1.ok, 'real_ok', r2.ok, 'blocked', {r2.blocked}, 'ops', numel(r2.ready), 'backup', r2.backup);
        fprintf('PLAN dry_ok=%d real_ok=%d ops=%d blocked=%d\n', out.dry_ok, out.real_ok, out.ops, numel(out.blocked));

    case 'verify'
        if ~bdIsLoaded(mdl), load_system(slx); end
        outDir = fullfile(root, '_덤프');
        emit_dump(mdl, outDir);
        emit_transtable(outDir);
        rep = compare_spec(specFile, outDir);
        if rep.ok
            plan = jsondecode(read_utf8(opsFile)); plan.applied = true;
            fid = fopen(opsFile, 'w', 'n', 'UTF-8'); fwrite(fid, unicode2native(jsonencode(plan, 'PrettyPrint', true), 'UTF-8'), 'uint8'); fclose(fid);
        end
        out = rep;
        fprintf('VERIFY total=%d ok=%d\n', rep.total, rep.ok);
        close_system(mdl, 0);
    end
end
