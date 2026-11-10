function report = finalizeSubviewerDisplay(modelPath, options)
%FINALIZESUBVIEWERDISPLAY Persist readable Subchart pages and viewports.
%   REPORT = FINALIZESUBVIEWERDISPLAY(MODELPATH) is the mandatory final
%   display pass for a newly created Stateflow model. The model must already
%   have its states and transitions laid out and saved. The function:
%     1. rejects Subcharts with the old large local-coordinate offset,
%     2. sizes each persisted Subchart page from its local graphics,
%     3. runs view/fitToView and stores a readable viewport,
%     4. closes and reopens the model, and
%     5. proves that Stateflow logic and object geometry did not change.
%
%   This function does not lay out states or route transitions. Those tasks
%   remain in scripts/layout_<model>.m because they depend on graph meaning.

arguments
    modelPath (1,1) string
    options.RequireLocalCoordinates (1,1) logical = true
end

profile = study.stateflow.graphicalLayoutProfile;
modelPath = canonicalPath(modelPath);
assert(isfile(modelPath), "study:stateflow:ModelNotFound", ...
    "Model was not found: %s", modelPath);
[~, modelName] = fileparts(modelPath);

if bdIsLoaded(modelName)
    loadedPath = canonicalPath(get_param(modelName, "FileName"));
    assert(loadedPath == modelPath, "study:stateflow:WrongLoadedModel", ...
        "A different model named %s is already loaded.", modelName);
    assert(strcmp(get_param(modelName, "Dirty"), "off"), ...
        "study:stateflow:UnsavedModel", ...
        "Save or discard unrelated model changes before finalizing views.");
else
    open_system(modelPath);
end

charts = findModelCharts(modelName);
assert(~isempty(charts), "study:stateflow:NoStateflowChart", ...
    "Model %s contains no Stateflow Chart.", modelName);
signatureBefore = captureModelSignature(charts);
specifications = collectPageSpecifications(charts);

if options.RequireLocalCoordinates && ~isempty(specifications)
    stateMinimum = specifications.StateBounds(:, 1:2);
    validMinimum = all(stateMinimum >= profile.LocalMinimumRange & ...
        stateMinimum <= profile.LocalMaximumRange, 2);
    assert(all(validMinimum), ...
        "study:stateflow:SubviewerLocalOriginInvalid", ...
        "At least one Subchart is not anchored to the validated local " + ...
        "range x=80..120, y=100..200. Never use the parent State Position " + ...
        "or subviewS.pos as the child layout canvas.");
end

save_system(modelName);
close_system(modelName, 0);
metadataReport = table;
if ~isempty(specifications)
    metadataReport = study.stateflow.normalizeSubviewerPageMetadata( ...
        modelPath, specifications);
end

open_system(modelPath);
charts = findModelCharts(modelName);
signatureAfterPage = captureModelSignature(charts);
assert(isequaln(signatureBefore, signatureAfterPage), ...
    "study:stateflow:PageNormalizationChangedModel", ...
    "Page normalization changed Stateflow logic or object geometry.");

fitReport = fitAllSubviewers(charts, specifications, profile);
for index = 1:numel(charts)
    view(charts(index));
    fitToView(charts(index));
    drawnow;
end
signatureBeforeViewportSave = captureModelSignature(charts);
save_system(modelName);
close_system(modelName, 0);

open_system(modelPath);
charts = findModelCharts(modelName);
signatureAfterViewportSave = captureModelSignature(charts);
assert(isequaln(signatureBeforeViewportSave, signatureAfterViewportSave), ...
    "study:stateflow:ViewportSaveChangedModel", ...
    "Saving the Subchart viewport changed Stateflow logic or geometry.");
fitReport = verifyStoredViewports(charts, fitReport, profile);
view(charts(1));
drawnow;

report = struct;
report.ModelPath = modelPath;
report.Profile = profile;
report.PageSpecifications = specifications;
report.MetadataChanges = metadataReport;
report.Viewports = fitReport;
report.LogicAndGeometryPreserved = true;
report.SaveCloseReopenVerified = true;
end

function specifications = collectPageSpecifications(charts)
tables = cell(numel(charts), 1);
for index = 1:numel(charts)
    tables{index} = study.stateflow.buildSubviewerPageSpecifications( ...
        charts(index));
end
if isempty(tables)
    specifications = table;
else
    specifications = vertcat(tables{:});
end
end

function fitReport = fitAllSubviewers(charts, specifications, profile)
rowCount = height(specifications);
scope = specifications.Scope;
chartId = specifications.ChartId;
chartPath = specifications.ChartPath;
ssid = specifications.SSID;
fitZoomFactor = nan(rowCount, 1);
requestedZoomFactor = nan(rowCount, 1);
magnification = nan(rowCount, 1);
estimatedWidthFraction = nan(rowCount, 1);
estimatedHeightFraction = nan(rowCount, 1);

for row = 1:rowCount
    [chart, subchart] = findSubviewer( ...
        charts, chartPath(row), ssid(row));
    view(subchart);
    drawnow;
    fitToView(subchart);
    drawnow;
    fitZoomFactor(row) = double(chart.Editor.ZoomFactor);
    graphicSize = specifications.GraphicBounds(row, 3:4) - ...
        specifications.GraphicBounds(row, 1:2);
    pageSize = specifications.PageRectangle(row, 3:4);
    fitFraction = graphicSize ./ pageSize;
    magnification(row) = max(1, min([ ...
        profile.TargetViewportFraction ./ fitFraction, ...
        profile.MaximumViewportMagnification]));
    chart.Editor.ZoomFactor = fitZoomFactor(row) * magnification(row);
    drawnow;
    requestedZoomFactor(row) = double(chart.Editor.ZoomFactor);
    estimatedWidthFraction(row) = fitFraction(1) * magnification(row);
    estimatedHeightFraction(row) = fitFraction(2) * magnification(row);
end

fitReport = table(scope, chartId, chartPath, ssid, fitZoomFactor, ...
    requestedZoomFactor, magnification, estimatedWidthFraction, ...
    estimatedHeightFraction, ...
    VariableNames=["Scope", "ChartId", "ChartPath", "SSID", "FitZoomFactor", ...
    "RequestedZoomFactor", "Magnification", ...
    "EstimatedWidthFraction", "EstimatedHeightFraction"]);
end

function report = verifyStoredViewports(charts, report, profile)
rowCount = height(report);
storedZoomFactor = nan(rowCount, 1);
viewportPersisted = false(rowCount, 1);
for row = 1:rowCount
    [chart, subchart] = findSubviewer( ...
        charts, report.ChartPath(row), report.SSID(row));
    view(subchart);
    drawnow;
    storedZoomFactor(row) = double(chart.Editor.ZoomFactor);
    tolerance = max(1e-8, abs(report.RequestedZoomFactor(row)) * 1e-6);
    viewportPersisted(row) = abs(storedZoomFactor(row) - ...
        report.RequestedZoomFactor(row)) <= tolerance;
end
assert(all(viewportPersisted), ...
    "study:stateflow:SubviewerViewportDidNotPersist", ...
    "At least one Subchart viewport did not survive save and reopen.");
largestAxisFraction = max([report.EstimatedWidthFraction, ...
    report.EstimatedHeightFraction], [], 2);
assert(all(largestAxisFraction >= profile.MinimumContentAxisFraction), ...
    "study:stateflow:SubviewerContentTooSmall", ...
    "At least one saved Subchart occupies less than 70%% of both axes.");
assert(all(report.EstimatedWidthFraction <= ...
    profile.MaximumContentFraction(1)) && ...
    all(report.EstimatedHeightFraction <= ...
    profile.MaximumContentFraction(2)), ...
    "study:stateflow:SubviewerContentCropped", ...
    "At least one saved Subchart viewport is too tightly cropped.");
report.StoredZoomFactor = storedZoomFactor;
report.ViewportPersisted = viewportPersisted;
end

function [chart, subchart] = findSubviewer(charts, chartPath, ssid)
chartPaths = arrayfun(@(item) string(item.Path), charts);
chartIndex = find(chartPaths == string(chartPath), 1);
assert(~isempty(chartIndex), "study:stateflow:ChartMissingAfterReload", ...
    "Stateflow Chart %s was not found after reload.", chartPath);
chart = charts(chartIndex);
states = chart.find("-isa", "Stateflow.State");
stateIndex = find(double([states.SSIdNumber]) == double(ssid), 1);
assert(~isempty(stateIndex) && logical(states(stateIndex).IsSubchart), ...
    "study:stateflow:SubviewerMissingAfterReload", ...
    "Subchart SSID %d was not found after reload.", ssid);
subchart = states(stateIndex);
end

function charts = findModelCharts(modelName)
root = sfroot;
machines = root.find("-isa", "Stateflow.Machine");
machineNames = arrayfun(@(item) string(item.Name), machines);
machine = machines(machineNames == string(modelName));
assert(isscalar(machine), "study:stateflow:MachineNotFound", ...
    "Expected one Stateflow machine named %s.", modelName);
charts = machine.find("-isa", "Stateflow.Chart");
if ~isempty(charts)
    paths = arrayfun(@(item) string(item.Path), charts);
    [~, order] = sort(paths);
    charts = charts(order);
end
end

function signature = captureModelSignature(charts)
signature = cell(numel(charts), 1);
for index = 1:numel(charts)
    chart = charts(index);
    item = struct;
    item.ChartPath = string(chart.Path);
    item.ChartName = string(chart.Name);
    item.ActionLanguage = string(chart.ActionLanguage);
    item.Decomposition = string(chart.Decomposition);
    item.States = captureStates(chart);
    item.Transitions = captureTransitions(chart);
    item.Junctions = captureJunctions(chart);
    item.Data = captureNamedDefinitions( ...
        chart.find("-isa", "Stateflow.Data"));
    item.Events = captureNamedDefinitions( ...
        chart.find("-isa", "Stateflow.Event"));
    signature{index} = item;
end
end

function value = captureStates(chart)
objects = chart.find("-isa", "Stateflow.State");
count = numel(objects);
ssid = zeros(count, 1);
name = strings(count, 1);
label = strings(count, 1);
parent = strings(count, 1);
position = zeros(count, 4);
fontSize = zeros(count, 1);
executionOrder = nan(count, 1);
decomposition = strings(count, 1);
isSubchart = false(count, 1);
for row = 1:count
    ssid(row) = double(objects(row).SSIdNumber);
    name(row) = string(objects(row).Name);
    label(row) = string(objects(row).LabelString);
    parent(row) = objectKey(objects(row).getParent);
    position(row, :) = double(objects(row).Position);
    fontSize(row) = double(objects(row).FontSize);
    executionOrder(row) = safeNumericProperty(objects(row), ...
        "ExecutionOrder");
    decomposition(row) = string(objects(row).Decomposition);
    isSubchart(row) = logical(objects(row).IsSubchart);
end
value = sortrows(table(ssid, name, label, parent, position, ...
    fontSize, executionOrder, decomposition, isSubchart), "ssid");
end

function value = captureTransitions(chart)
objects = chart.find("-isa", "Stateflow.Transition");
count = numel(objects);
ssid = zeros(count, 1);
source = strings(count, 1);
destination = strings(count, 1);
label = strings(count, 1);
executionOrder = nan(count, 1);
sourceOClock = nan(count, 1);
destinationOClock = nan(count, 1);
sourceEndpoint = nan(count, 2);
midPoint = nan(count, 2);
destinationEndpoint = nan(count, 2);
labelPosition = nan(count, 4);
fontSize = nan(count, 1);
for row = 1:count
    ssid(row) = double(objects(row).SSIdNumber);
    source(row) = objectKey(objects(row).Source);
    destination(row) = objectKey(objects(row).Destination);
    label(row) = string(objects(row).LabelString);
    executionOrder(row) = double(objects(row).ExecutionOrder);
    sourceOClock(row) = double(objects(row).SourceOClock);
    destinationOClock(row) = double(objects(row).DestinationOClock);
    sourceEndpoint(row, :) = double(objects(row).SourceEndpoint);
    midPoint(row, :) = double(objects(row).MidPoint);
    destinationEndpoint(row, :) = double(objects(row).DestinationEndpoint);
    labelPosition(row, :) = double(objects(row).LabelPosition);
    fontSize(row) = double(objects(row).FontSize);
end
value = sortrows(table(ssid, source, destination, label, ...
    executionOrder, sourceOClock, destinationOClock, sourceEndpoint, ...
    midPoint, destinationEndpoint, labelPosition, fontSize), "ssid");
end

function value = captureJunctions(chart)
objects = chart.find("-isa", "Stateflow.Junction");
count = numel(objects);
ssid = zeros(count, 1);
parent = strings(count, 1);
position = cell(count, 1);
for row = 1:count
    ssid(row) = double(objects(row).SSIdNumber);
    parent(row) = objectKey(objects(row).getParent);
    position{row} = double(objects(row).Position);
end
value = sortrows(table(ssid, parent, position), "ssid");
end

function value = captureNamedDefinitions(objects)
count = numel(objects);
ssid = zeros(count, 1);
name = strings(count, 1);
scope = strings(count, 1);
for row = 1:count
    ssid(row) = double(objects(row).SSIdNumber);
    name(row) = string(objects(row).Name);
    scope(row) = string(objects(row).Scope);
end
value = sortrows(table(ssid, name, scope), "ssid");
end

function key = objectKey(object)
if isempty(object)
    key = "<none>";
elseif isa(object, "Stateflow.Chart")
    key = "Chart:" + string(object.Path);
elseif isprop(object, "SSIdNumber")
    key = string(class(object)) + ":" + ...
        string(double(object.SSIdNumber));
else
    key = string(class(object));
end
end

function value = safeNumericProperty(object, propertyName)
value = NaN;
try
    candidate = double(object.(propertyName));
    if isscalar(candidate)
        value = candidate;
    end
catch
end
end

function path = canonicalPath(path)
path = string(char(java.io.File(char(path)).getCanonicalPath));
end
