function report = normalizeSubviewerPageMetadata(modelPath, specifications)
%NORMALIZESUBVIEWERPAGEMETADATA Fit persisted Subchart pages to content.
%   Stateflow R2025b exposes Subchart zoom through Stateflow.Editor, but the
%   persisted local page rectangle (subviewS.pos) is read-only. Space/Fit
%   fits that page, so a stale oversized rectangle makes valid graphics
%   appear tiny. This function changes only each requested page rectangle
%   while the model is closed. Stateflow object geometry and logic are not
%   changed.

arguments
    modelPath (1,1) string
    specifications table
end

modelPath = canonicalPath(modelPath);
assert(isfile(modelPath), "study:stateflow:ModelNotFound", ...
    "Model was not found: %s", modelPath);
[~, modelName] = fileparts(modelPath);
assert(~bdIsLoaded(modelName), "study:stateflow:ModelMustBeClosed", ...
    "Close %s before normalizing Subchart page metadata.", modelName);
requiredVariables = ["ChartName", "SSID", "PageRectangle"];
assert(all(ismember(requiredVariables, ...
    string(specifications.Properties.VariableNames))), ...
    "study:stateflow:InvalidPageSpecifications", ...
    "Specifications require ChartName, SSID, and PageRectangle variables.");
assert(size(specifications.PageRectangle, 2) == 4 && ...
    all(isfinite(specifications.PageRectangle), "all") && ...
    all(specifications.PageRectangle(:, 1:2) >= 0, "all") && ...
    all(specifications.PageRectangle(:, 3:4) > 0, "all"), ...
    "study:stateflow:InvalidPageRectangle", ...
    "Every Subchart page rectangle must be finite and positive.");

modelFolder = string(fileparts(modelPath));
extractRoot = string(tempname(modelFolder));
temporaryZip = string(tempname(modelFolder)) + ".zip";
mkdir(extractRoot);
cleanup = onCleanup(@() cleanupTemporaryFiles( ...
    extractRoot, temporaryZip, modelFolder));
unzip(modelPath, extractRoot);

matched = false(height(specifications), 1);
previousRectangle = nan(height(specifications), 4);
chartFiles = dir(fullfile(extractRoot, "simulink", "stateflow", ...
    "chart_*.xml"));
assert(~isempty(chartFiles), "study:stateflow:StateflowXmlMissing", ...
    "The SLX contains no Stateflow chart XML.");
for row = 1:height(specifications)
    chartName = string(specifications.ChartName(row));
    ssid = double(specifications.SSID(row));
    pattern = sprintf([ ...
        '(?s)(<state SSID="%d">.*?<subviewS>.*?' ...
        '<P Name="pos">)\\[([^\\]]+)\\](</P>)'], ssid);
    chartNamePattern = sprintf('<P Name="name">%s</P>', ...
        regexptranslate("escape", char(chartName)));
    matchingFile = "";
    matchingXml = "";
    tokens = {};
    for fileIndex = 1:numel(chartFiles)
        candidatePath = string(fullfile(chartFiles(fileIndex).folder, ...
            chartFiles(fileIndex).name));
        candidateXml = fileread(candidatePath);
        if isempty(regexp(candidateXml, chartNamePattern, "once"))
            continue
        end
        candidateTokens = regexp(candidateXml, pattern, "tokens", "once");
        if isempty(candidateTokens)
            continue
        end
        assert(strlength(matchingFile) == 0, ...
            "study:stateflow:AmbiguousSubchartPage", ...
            "Chart %s and Subchart SSID %d matched multiple XML files.", ...
            chartName, ssid);
        matchingFile = candidatePath;
        matchingXml = candidateXml;
        tokens = candidateTokens;
    end
    assert(strlength(matchingFile) > 0, ...
        "study:stateflow:SubchartPageNotFound", ...
        "Subchart SSID %d was not found in Chart %s.", ssid, chartName);
    values = sscanf(tokens{2}, "%f").';
    assert(numel(values) == 4, ...
        "study:stateflow:InvalidPersistedPageRectangle", ...
        "Subchart SSID %d has an invalid persisted page rectangle.", ssid);
    previousRectangle(row, :) = values;
    rectangle = specifications.PageRectangle(row, :);
    replacement = sprintf('$1[%g %g %g %g]$3', rectangle);
    updated = regexprep(matchingXml, pattern, replacement, "once");
    writeUtf8Text(matchingFile, updated);
    matched(row) = true;
end
assert(all(matched), "study:stateflow:SubchartPageNotFound", ...
    "At least one requested Subchart page was not found.");

zip(temporaryZip, "*", extractRoot);
assert(isfile(temporaryZip), "study:stateflow:PageArchiveBuildFailed", ...
    "Failed to rebuild the candidate SLX archive.");
movefile(temporaryZip, modelPath, "f");

report = specifications;
report.PreviousPageRectangle = previousRectangle;
report.PageWidthReduction = previousRectangle(:, 3) - ...
    specifications.PageRectangle(:, 3);
report.PageHeightReduction = previousRectangle(:, 4) - ...
    specifications.PageRectangle(:, 4);
clear cleanup
cleanupTemporaryFiles(extractRoot, temporaryZip, modelFolder);
end

function path = canonicalPath(path)
path = string(char(java.io.File(char(path)).getCanonicalPath));
end

function writeUtf8Text(path, value)
writer = fopen(path, "w", "n", "UTF-8");
assert(writer >= 0, "study:stateflow:StateflowXmlWriteFailed", ...
    "Unable to write %s.", path);
cleanup = onCleanup(@() fclose(writer));
fwrite(writer, value, "char");
clear cleanup
end

function cleanupTemporaryFiles(extractRoot, temporaryZip, modelFolder)
extractRoot = canonicalPath(extractRoot);
temporaryZip = canonicalPath(temporaryZip);
modelFolder = canonicalPath(modelFolder);
assert(startsWith(extractRoot, modelFolder + filesep) && ...
    startsWith(temporaryZip, modelFolder + filesep), ...
    "study:stateflow:UnsafeTemporaryPath", ...
    "Refusing to clean a temporary path outside the model folder.");
if isfolder(extractRoot)
    rmdir(extractRoot, "s");
end
if isfile(temporaryZip)
    delete(temporaryZip);
end
end
