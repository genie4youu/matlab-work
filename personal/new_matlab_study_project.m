function project = new_matlab_study_project(projectName, options)
%NEW_MATLAB_STUDY_PROJECT Create an independent MATLAB study project.
%   PROJECT = NEW_MATLAB_STUDY_PROJECT(PROJECTNAME) copies the standard
%   study-project template into projects/PROJECTNAME and creates a MATLAB
%   Project. Existing files and folders are never overwritten.
%
%   PROJECT = NEW_MATLAB_STUDY_PROJECT(..., INITIALIZEGIT=FALSE) skips
%   local Git repository initialization. The default is TRUE.

arguments
    projectName (1, 1) string
    options.InitializeGit (1, 1) logical = true
end

if isempty(regexp(projectName, "^[a-z][a-z0-9_]*$", "once"))
    error("studyproject:InvalidName", ...
        "Project name must use lowercase snake_case and start with a letter.");
end

workspaceRoot = fileparts(mfilename("fullpath"));
templateRoot = fullfile(workspaceRoot, "templates", "matlab_study_project");
projectsRoot = fullfile(workspaceRoot, "projects");
projectRoot = fullfile(projectsRoot, projectName);

if ~isfolder(templateRoot)
    error("studyproject:MissingTemplate", ...
        "Project template was not found: %s", templateRoot);
end

if isfolder(projectRoot) || isfile(projectRoot)
    error("studyproject:TargetExists", ...
        "The target already exists and was not changed: %s", projectRoot);
end

templateFiles = dir(fullfile(templateRoot, "**", "*"));
templateFiles = templateFiles(~[templateFiles.isdir]);
relativeFiles = strings(numel(templateFiles), 1);
for fileIndex = 1:numel(templateFiles)
    absoluteFile = fullfile(templateFiles(fileIndex).folder, templateFiles(fileIndex).name);
    relativeFiles(fileIndex) = erase(absoluteFile, templateRoot + filesep);
end

[copySucceeded, copyMessage] = copyfile(templateRoot, projectRoot);
if ~copySucceeded
    error("studyproject:CopyFailed", ...
        "Could not create the project folder: %s", copyMessage);
end

requiredStateflowAssets = [ ...
    fullfile(projectRoot, "docs", "STATEFLOW_GRAPHICAL_STANDARD.md")
    fullfile(projectRoot, "src", "+study", "+stateflow", ...
        "graphicalLayoutProfile.m")
    fullfile(projectRoot, "src", "+study", "+stateflow", ...
        "buildSubviewerPageSpecifications.m")
    fullfile(projectRoot, "src", "+study", "+stateflow", ...
        "normalizeSubviewerPageMetadata.m")
    fullfile(projectRoot, "src", "+study", "+stateflow", ...
        "finalizeSubviewerDisplay.m")
    fullfile(projectRoot, "tests", "unit", ...
        "StateflowDisplayProfileTest.m")
    ];
assert(all(isfile(requiredStateflowAssets)), ...
    "studyproject:MissingStateflowDefaults", ...
    "The project was not created with the required Stateflow display profile.");

if options.InitializeGit
    gitCommand = sprintf('git -C "%s" init --initial-branch=main', projectRoot);
    [gitStatus, gitOutput] = system(gitCommand);
    if gitStatus ~= 0
        warning("studyproject:GitInitializationFailed", ...
            "Project files were created, but Git initialization failed:\n%s", gitOutput);
    end
end

try
    openProject = currentProject;
    close(openProject);
catch projectError
    if projectError.identifier ~= "MATLAB:project:api:NoProjectCurrentlyLoaded"
        rethrow(projectError);
    end
end

project = matlab.project.createProject( ...
    "Folder", projectRoot, ...
    "Name", projectName);
project.Description = "MATLAB 학습 프로젝트: " + projectName;

for fileIndex = 1:numel(relativeFiles)
    addFile(project, relativeFiles(fileIndex));
end

pathFolders = [
    projectRoot
    fullfile(projectRoot, "src")
    fullfile(projectRoot, "models")
    fullfile(projectRoot, "scripts")
];
for folderIndex = 1:numel(pathFolders)
    addPath(project, pathFolders(folderIndex));
end

workFolder = fullfile(projectRoot, "work");
if ~isfolder(workFolder)
    mkdir(workFolder);
end
project.SimulinkCacheFolder = workFolder;
project.SimulinkCodeGenFolder = workFolder;
project.DependencyCacheFile = fullfile(workFolder, "dependencies.graphml");

fprintf("MATLAB study project created: %s\n", projectRoot);
if options.InitializeGit && gitStatus == 0
    fprintf("Local Git repository initialized with branch main.\n");
end
fprintf("Next: open 00_여기서_시작.md, edit README.md, and add the project to projects/README.md.\n");
fprintf(["New Stateflow charts automatically inherit the validated local " ...
    "position/page/fit profile. Finish each layout with " ...
    "study.stateflow.finalizeSubviewerDisplay(ModelPath).\n"]);
end
