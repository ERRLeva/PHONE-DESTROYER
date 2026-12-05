using UnityEngine;

namespace PhoneDestroyer
{
    public class PrototypeWorld : MonoBehaviour
    {
        private Material wallMat;
        private Material floorMat;
        private Material trimMat;
        private Material phoneMat;
        private Material screenMat;

        private void Start()
        {
            CreateMaterials();
            BuildApartment();
            BuildPlayer();
            BuildPhone();
            RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Flat;
            RenderSettings.ambientLight = new Color(0.52f, 0.55f, 0.62f);
        }

        private void CreateMaterials()
        {
            wallMat = MakeMaterial("Warm apartment walls", new Color(0.78f, 0.75f, 0.68f));
            floorMat = MakeMaterial("Oak-like floor", new Color(0.34f, 0.20f, 0.11f));
            trimMat = MakeMaterial("White trim", new Color(0.88f, 0.86f, 0.80f));
            phoneMat = MakeMaterial("Graphite phone body", new Color(0.055f, 0.065f, 0.08f));
            screenMat = MakeMaterial("Phone glass", new Color(0.025f, 0.10f, 0.16f));
        }

        private Material MakeMaterial(string label, Color color)
        {
            var material = new Material(Shader.Find("Universal Render Pipeline/Lit"));
            if (material.shader == null || material.shader.name.Contains("InternalError"))
                material.shader = Shader.Find("Standard");
            material.name = label;
            material.color = color;
            return material;
        }

        private void BuildApartment()
        {
            Cube("Floor", new Vector3(0f, -0.12f, 0f), new Vector3(8f, 0.24f, 8f), floorMat);
            Cube("Ceiling", new Vector3(0f, 3.1f, 0f), new Vector3(8f, 0.2f, 8f), trimMat);
            Cube("Back wall", new Vector3(0f, 1.5f, 4f), new Vector3(8f, 3f, 0.2f), wallMat);
            Cube("Left wall", new Vector3(-4f, 1.5f, 0f), new Vector3(0.2f, 3f, 8f), wallMat);
            Cube("Right wall", new Vector3(4f, 1.5f, 0f), new Vector3(0.2f, 3f, 8f), wallMat);
            Cube("Front wall left", new Vector3(-2.7f, 1.5f, -4f), new Vector3(2.6f, 3f, 0.2f), wallMat);
            Cube("Front wall right", new Vector3(2.7f, 1.5f, -4f), new Vector3(2.6f, 3f, 0.2f), wallMat);
            Cube("Front wall above doorway", new Vector3(0f, 2.55f, -4f), new Vector3(2.8f, 0.9f, 0.2f), wallMat);
            Cube("Interior partition", new Vector3(1.7f, 1.5f, 1.3f), new Vector3(0.16f, 3f, 3.2f), wallMat);
            Cube("Kitchen counter", new Vector3(-2.55f, 0.92f, 2.6f), new Vector3(2.2f, 0.18f, 0.72f), trimMat);
            Cube("Sofa base", new Vector3(-2.5f, 0.35f, -1.5f), new Vector3(2.2f, 0.55f, 0.9f), trimMat);
            Cube("Sofa back", new Vector3(-2.5f, 0.82f, -1.92f), new Vector3(2.2f, 0.8f, 0.18f), trimMat);
            Cube("Coffee table", new Vector3(0f, 0.42f, -1.6f), new Vector3(1.5f, 0.12f, 0.8f), floorMat);

            var lightObject = new GameObject("Warm ceiling light");
            lightObject.transform.position = new Vector3(0f, 2.75f, 0f);
            var light = lightObject.AddComponent<Light>();
            light.type = LightType.Point;
            light.range = 10f;
            light.intensity = 2.2f;
            light.color = new Color(1f, 0.88f, 0.72f);
            light.shadows = LightShadows.Soft;

            var window = Cube("Window glass", new Vector3(-1.8f, 1.85f, 3.87f), new Vector3(1.8f, 1.25f, 0.025f),
                MakeMaterial("Blue tinted window", new Color(0.30f, 0.55f, 0.70f, 0.35f)));
            window.GetComponent<Renderer>().material.SetFloat("_Smoothness", 0.8f);
        }

        private void BuildPlayer()
        {
            var player = new GameObject("Player");
            player.transform.position = new Vector3(0f, 0.1f, -2.7f);
            var controller = player.AddComponent<CharacterController>();
            controller.height = 1.8f;
            controller.radius = 0.32f;
            controller.center = new Vector3(0f, 0.9f, 0f);
            player.AddComponent<FirstPersonPlayer>();
            player.AddComponent<PhonePlayerInteraction>();
        }

        private void BuildPhone()
        {
            var phone = new GameObject("Prototype smartphone");
            phone.transform.position = new Vector3(0.0f, 0.95f, 0.3f);
            phone.transform.rotation = Quaternion.Euler(0f, 18f, 0f);
            var body = GameObject.CreatePrimitive(PrimitiveType.Cube);
            body.name = "Phone body";
            body.transform.SetParent(phone.transform, false);
            body.transform.localScale = new Vector3(0.105f, 0.20f, 0.018f);
            body.GetComponent<Renderer>().material = phoneMat;
            var screen = GameObject.CreatePrimitive(PrimitiveType.Cube);
            screen.name = "Glass display";
            screen.transform.SetParent(phone.transform, false);
            screen.transform.localPosition = new Vector3(0f, 0f, -0.010f);
            screen.transform.localScale = new Vector3(0.091f, 0.177f, 0.002f);
            screen.GetComponent<Renderer>().material = screenMat;
            Destroy(screen.GetComponent<Collider>());
            var collider = phone.AddComponent<BoxCollider>();
            collider.size = new Vector3(0.12f, 0.22f, 0.035f);
            phone.AddComponent<Rigidbody>();
            phone.AddComponent<PhoneInteractable>();
        }

        private GameObject Cube(string label, Vector3 position, Vector3 scale, Material material)
        {
            var item = GameObject.CreatePrimitive(PrimitiveType.Cube);
            item.name = label;
            item.transform.position = position;
            item.transform.localScale = scale;
            item.GetComponent<Renderer>().material = material;
            return item;
        }
    }
}
