using UnityEngine;

namespace PhoneDestroyer
{
    public class PhonePlayerInteraction : MonoBehaviour
    {
        [SerializeField] private float reach = 2.8f;
        [SerializeField] private float throwImpulse = 4.5f;
        [SerializeField] private Transform holdPoint;
        private PhoneInteractable heldPhone;
        private Camera viewCamera;
        private string status = "Найди смартфон и нажми «Взять».";

        private void Start()
        {
            viewCamera = GetComponentInChildren<Camera>();
            if (holdPoint == null && viewCamera != null)
            {
                var anchor = new GameObject("Phone Hold Point");
                anchor.transform.SetParent(viewCamera.transform);
                anchor.transform.localPosition = new Vector3(0.28f, -0.22f, 0.62f);
                anchor.transform.localRotation = Quaternion.identity;
                holdPoint = anchor.transform;
            }
        }

        private void Update()
        {
            if (heldPhone != null && holdPoint != null)
            {
                heldPhone.transform.position = Vector3.Lerp(heldPhone.transform.position, holdPoint.position, Time.deltaTime * 16f);
                heldPhone.transform.rotation = Quaternion.Slerp(heldPhone.transform.rotation, holdPoint.rotation, Time.deltaTime * 16f);
            }

            if (Input.GetKeyDown(KeyCode.E)) TryPickup();
            if (Input.GetKeyDown(KeyCode.Q)) Drop(false);
            if (Input.GetKeyDown(KeyCode.G)) Drop(true);
            if (Input.GetMouseButtonDown(0) && heldPhone == null) TryPickup();
        }

        public void TryPickup()
        {
            if (heldPhone != null || viewCamera == null) return;
            if (Physics.Raycast(viewCamera.transform.position, viewCamera.transform.forward, out RaycastHit hit, reach))
            {
                PhoneInteractable phone = hit.collider.GetComponentInParent<PhoneInteractable>();
                if (phone != null)
                {
                    heldPhone = phone;
                    heldPhone.Body.isKinematic = true;
                    status = "Телефон в руках. Можно отпустить или бросить.";
                    return;
                }
            }
            status = "Подойди ближе и посмотри на смартфон.";
        }

        public void Drop(bool throwObject)
        {
            if (heldPhone == null) return;
            Rigidbody body = heldPhone.Body;
            body.isKinematic = false;
            if (throwObject && viewCamera != null)
                body.AddForce(viewCamera.transform.forward * throwImpulse, ForceMode.VelocityChange);
            heldPhone = null;
            status = throwObject ? "Игровой бросок выполнен." : "Телефон отпущен.";
        }

        private void OnGUI()
        {
            const int width = 190;
            int x = Screen.width - width - 18;
            GUI.Box(new Rect(x, 18, width, 92), "PHONE DESTROYER");
            GUI.Label(new Rect(x + 12, 48, width - 24, 26), status);
            if (heldPhone == null)
            {
                if (GUI.Button(new Rect(x, 116, width, 52), "ВЗЯТЬ  [E]")) TryPickup();
            }
            else
            {
                if (GUI.Button(new Rect(x, 116, width, 48), "ОТПУСТИТЬ  [Q]")) Drop(false);
                if (GUI.Button(new Rect(x, 170, width, 48), "БРОСИТЬ  [G]")) Drop(true);
            }
        }
    }
}
