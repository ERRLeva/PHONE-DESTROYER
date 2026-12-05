#if UNITY_EDITOR
using System.IO;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEditor.SceneManagement;

namespace PhoneDestroyer.Editor
{
    public static class ProjectBootstrap
    {
        public const string ScenePath = "Assets/Scenes/ApartmentPrototype.unity";

        static ProjectBootstrap()
        {
            EditorApplication.delayCall += EnsurePrototypeSceneExists;
        }

        private static void EnsurePrototypeSceneExists()
        {
            if (!Application.isBatchMode && !File.Exists(ScenePath))
                GenerateScene();
        }

        [MenuItem("PHONE DESTROYER/Generate Prototype Scene")]
        public static void GenerateScene()
        {
            Directory.CreateDirectory("Assets/Scenes");
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            var root = new GameObject("PHONE DESTROYER Prototype World");
            root.AddComponent<PrototypeWorld>();
            EditorSceneManager.SaveScene(scene, ScenePath);
            AddSceneToBuildSettings();
            Debug.Log("PHONE DESTROYER prototype scene generated: " + ScenePath);
        }

        private static void AddSceneToBuildSettings()
        {
            EditorBuildSettings.scenes = new[]
            {
                new EditorBuildSettingsScene(ScenePath, true)
            };
        }

        public static void BuildAndroid()
        {
            if (!File.Exists(ScenePath))
                GenerateScene();
            AddSceneToBuildSettings();

            EditorUserBuildSettings.SwitchActiveBuildTarget(
                BuildTargetGroup.Android, BuildTarget.Android);

            PlayerSettings.productName = "PHONE DESTROYER";
            PlayerSettings.companyName = "ERRLeva";
            PlayerSettings.applicationIdentifier = "com.errleva.phonedestroyer";
            PlayerSettings.bundleVersion = "0.1.0";
            PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel26;
            PlayerSettings.Android.targetSdkVersion = AndroidSdkVersions.AndroidApiLevelAuto;
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
            PlayerSettings.SetScriptingBackend(BuildTargetGroup.Android, ScriptingImplementation.IL2CPP);
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;

            Directory.CreateDirectory("Builds/Android");
            var options = new BuildPlayerOptions
            {
                scenes = new[] { ScenePath },
                locationPathName = "Builds/Android/PHONE-DESTROYER.apk",
                target = BuildTarget.Android,
                options = BuildOptions.None
            };

            BuildReport report = BuildPipeline.BuildPlayer(options);
            if (report.summary.result != BuildResult.Succeeded)
                throw new System.Exception("Android build failed: " + report.summary.result);
            Debug.Log("PHONE DESTROYER APK built: " + options.locationPathName);
        }
    }
}
#endif
