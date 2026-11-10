classdef StateflowDisplayProfileTest < matlab.unittest.TestCase
    %STATEFLOWDISPLAYPROFILETEST Guard the workspace-wide chart defaults.

    methods (Test)
        function validatedPositionAndPageDefaults(testCase)
            profile = study.stateflow.graphicalLayoutProfile;

            testCase.verifyEqual(profile.LocalStart, [100 120]);
            testCase.verifyEqual( ...
                profile.LocalStartWithTopReturnLane, [100 200]);
            testCase.verifyEqual(profile.LocalMinimumRange, [80 100]);
            testCase.verifyEqual(profile.LocalMaximumRange, [120 200]);
            testCase.verifyEqual(profile.MinimumPagePadding, 60);
            testCase.verifyEqual(profile.TargetPageUtilization, ...
                [0.90 0.82], AbsTol=1e-12);
            testCase.verifyEqual(profile.TargetViewportFraction, ...
                [0.90 0.76], AbsTol=1e-12);
        end

        function readableViewportGateIsConsistent(testCase)
            profile = study.stateflow.graphicalLayoutProfile;

            testCase.verifyGreaterThanOrEqual( ...
                profile.TargetPageUtilization, ...
                profile.MinimumContentAxisFraction);
            testCase.verifyLessThanOrEqual( ...
                profile.TargetPageUtilization, ...
                profile.MaximumContentFraction);
            testCase.verifyGreaterThanOrEqual( ...
                profile.MaximumViewportMagnification, 1);
        end
    end
end
