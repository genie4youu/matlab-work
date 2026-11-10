function specifications = buildSubviewerPageSpecifications(chart)
%BUILDSUBVIEWERPAGESPECIFICATIONS Fit Subchart pages to local graphics.
%   SPECIFICATIONS = BUILDSUBVIEWERPAGESPECIFICATIONS(CHART) discovers all
%   Subcharts below CHART. Parent-chart State positions and the existing
%   subviewS.pos are deliberately ignored. Page rectangles are derived only
%   from each Subchart's local graphical objects.

arguments
    chart (1,1) Stateflow.Chart
end

profile = study.stateflow.graphicalLayoutProfile;
states = chart.find("-isa", "Stateflow.State");
transitions = chart.find("-isa", "Stateflow.Transition");
subcharts = states(logical([states.IsSubchart]));

chartId = zeros(0, 1);
chartName = strings(0, 1);
chartPath = strings(0, 1);
ssid = zeros(0, 1);
scope = strings(0, 1);
stateBounds = zeros(0, 4);
graphicBounds = zeros(0, 4);
pageRectangle = zeros(0, 4);

for index = 1:numel(subcharts)
    localStates = states(arrayfun(@(item) ...
        isequal(item.Subviewer, subcharts(index)), states));
    if isempty(localStates)
        continue
    end
    localTransitions = transitions(arrayfun(@(item) ...
        isequal(item.Subviewer, subcharts(index)), transitions));
    localStateBounds = boundsFromRectangles(localStates);
    localGraphicBounds = boundsFromGraphics( ...
        chart, subcharts(index), localStates, localTransitions);
    assert(all(isfinite(localGraphicBounds)), ...
        "study:stateflow:EmptySubviewerGraphics", ...
        "Subchart %s has no finite graphical bounds.", ...
        subcharts(index).Name);
    assert(all(localGraphicBounds(1:2) >= 0), ...
        "study:stateflow:NegativeSubviewerCoordinates", ...
        "Subchart %s contains graphics at negative local coordinates.", ...
        subcharts(index).Name);

    contentSize = localGraphicBounds(3:4) - localGraphicBounds(1:2);
    pageSize = max(contentSize ./ profile.TargetPageUtilization, ...
        contentSize + 2 * profile.MinimumPagePadding);
    pageMinimum = max([0 0], floor((localGraphicBounds(1:2) + ...
        localGraphicBounds(3:4) - pageSize) / 2));
    pageMaximum = pageMinimum + ceil(pageSize);

    chartId(end + 1, 1) = double(chart.Id); %#ok<AGROW>
    chartName(end + 1, 1) = string(chart.Name); %#ok<AGROW>
    chartPath(end + 1, 1) = string(chart.Path); %#ok<AGROW>
    ssid(end + 1, 1) = double(subcharts(index).SSIdNumber); %#ok<AGROW>
    scope(end + 1, 1) = string(chart.Path) + "/" + ...
        string(subcharts(index).Name); %#ok<AGROW>
    stateBounds(end + 1, :) = localStateBounds; %#ok<AGROW>
    graphicBounds(end + 1, :) = localGraphicBounds; %#ok<AGROW>
    pageRectangle(end + 1, :) = [pageMinimum, ...
        pageMaximum - pageMinimum]; %#ok<AGROW>
end

specifications = table(chartId, chartName, chartPath, ssid, scope, stateBounds, ...
    graphicBounds, pageRectangle, ...
    VariableNames=["ChartId", "ChartName", "ChartPath", "SSID", ...
    "Scope", "StateBounds", "GraphicBounds", "PageRectangle"]);
end

function bounds = boundsFromRectangles(objects)
minimum = [inf inf];
maximum = [-inf -inf];
for index = 1:numel(objects)
    rectangle = double(objects(index).Position);
    minimum = min(minimum, rectangle(1:2));
    maximum = max(maximum, rectangle(1:2) + rectangle(3:4));
end
bounds = [minimum maximum];
end

function bounds = boundsFromGraphics(chart, subviewer, states, transitions)
minimum = [inf inf];
maximum = [-inf -inf];
for index = 1:numel(states)
    [minimum, maximum] = includePosition( ...
        minimum, maximum, double(states(index).Position));
end
for index = 1:numel(transitions)
    points = [double(transitions(index).SourceEndpoint); ...
        double(transitions(index).MidPoint); ...
        double(transitions(index).DestinationEndpoint)];
    points = points(all(isfinite(points), 2), :);
    if ~isempty(points)
        minimum = min(minimum, min(points, [], 1));
        maximum = max(maximum, max(points, [], 1));
    end
    if strlength(string(transitions(index).LabelString)) > 0
        [minimum, maximum] = includePosition(minimum, maximum, ...
            double(transitions(index).LabelPosition));
    end
end

graphicalClasses = ["Stateflow.Junction", "Stateflow.Function", ...
    "Stateflow.EMFunction", "Stateflow.TruthTable", "Stateflow.Box"];
for className = graphicalClasses
    objects = chart.find("-isa", className);
    for index = 1:numel(objects)
        if ~belongsToSubviewer(objects(index), subviewer) || ...
                ~isprop(objects(index), "Position")
            continue
        end
        [minimum, maximum] = includePosition(minimum, maximum, ...
            double(objects(index).Position));
    end
end

if any(~isfinite([minimum maximum]))
    bounds = [NaN NaN NaN NaN];
else
    bounds = [minimum maximum];
end
end

function present = belongsToSubviewer(object, subviewer)
present = false;
try
    present = isequal(object.Subviewer, subviewer);
catch
    try
        present = isequal(object.getParent, subviewer);
    catch
    end
end
end

function [minimum, maximum] = includePosition(minimum, maximum, position)
if numel(position) < 2 || any(~isfinite(position))
    return
end
if numel(position) >= 4
    rectangleMinimum = position(1:2);
    rectangleMaximum = position(1:2) + max(position(3:4), 0);
else
    rectangleMinimum = position(1:2);
    rectangleMaximum = position(1:2);
end
minimum = min(minimum, rectangleMinimum);
maximum = max(maximum, rectangleMaximum);
end
