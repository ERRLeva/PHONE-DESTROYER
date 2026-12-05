using UnityEngine;

namespace PhoneDestroyer
{
    [RequireComponent(typeof(CharacterController))]
    public class FirstPersonPlayer : MonoBehaviour
    {
        [SerializeField] private float moveSpeed = 3.8f;
        [SerializeField] private float lookSensitivity = 0.12f;
        [SerializeField] private float gravity = -18f;
        private CharacterController controller;
        private Camera viewCamera;
        private float pitch;
        private float verticalVelocity;
        private Vector2 moveInput;
        private Vector2 lookInput;
        private int moveFinger = -1;
        private int lookFinger = -1;

        public Camera ViewCamera => viewCamera;

        private void Awake()
        {
            controller = GetComponent<CharacterController>();
            viewCamera = GetComponentInChildren<Camera>();
            if (viewCamera == null)
            {
                var cameraObject = new GameObject("Player Camera");
                cameraObject.transform.SetParent(transform);
                cameraObject.transform.localPosition = new Vector3(0f, 1.58f, 0f);
                viewCamera = cameraObject.AddComponent<Camera>();
                cameraObject.tag = "MainCamera";
            }
        }

        private void Update()
        {
            ReadTouchInput();

            float horizontal = Input.GetAxisRaw("Horizontal") + moveInput.x;
            float vertical = Input.GetAxisRaw("Vertical") + moveInput.y;
            Vector3 move = (transform.right * horizontal + transform.forward * vertical);
            if (move.sqrMagnitude > 1f) move.Normalize();

            if (controller.isGrounded && verticalVelocity < 0f)
                verticalVelocity = -2f;
            verticalVelocity += gravity * Time.deltaTime;
            move.y = verticalVelocity;
            controller.Move(move * moveSpeed * Time.deltaTime);

            float mouseX = Input.GetAxis("Mouse X") * 2.2f;
            float mouseY = Input.GetAxis("Mouse Y") * 2.2f;
            transform.Rotate(Vector3.up * (mouseX + lookInput.x * lookSensitivity));
            pitch = Mathf.Clamp(pitch - mouseY - lookInput.y * lookSensitivity, -78f, 78f);
            viewCamera.transform.localRotation = Quaternion.Euler(pitch, 0f, 0f);
        }

        private void ReadTouchInput()
        {
            moveInput = Vector2.zero;
            lookInput = Vector2.zero;
            if (Input.touchCount == 0)
            {
                moveFinger = -1;
                lookFinger = -1;
                return;
            }

            foreach (Touch touch in Input.touches)
            {
                if (touch.phase == TouchPhase.Began)
                {
                    if (touch.position.x < Screen.width * 0.48f && moveFinger == -1)
                        moveFinger = touch.fingerId;
                    else if (touch.position.x >= Screen.width * 0.48f && lookFinger == -1)
                        lookFinger = touch.fingerId;
                }

                if (touch.fingerId == moveFinger)
                {
                    Vector2 origin = new Vector2(Screen.width * 0.22f, Screen.height * 0.24f);
                    moveInput = Vector2.ClampMagnitude((touch.position - origin) / (Screen.height * 0.19f), 1f);
                    if (touch.phase == TouchPhase.Ended || touch.phase == TouchPhase.Canceled)
                        moveFinger = -1;
                }
                else if (touch.fingerId == lookFinger)
                {
                    if (touch.phase == TouchPhase.Moved)
                        lookInput = touch.deltaPosition;
                    if (touch.phase == TouchPhase.Ended || touch.phase == TouchPhase.Canceled)
                        lookFinger = -1;
                }
            }
        }

        private void OnGUI()
        {
            if (Application.isEditor) return;
            GUI.color = new Color(1f, 1f, 1f, 0.35f);
            GUI.Box(new Rect(18, Screen.height - 150, 150, 120), "ДВИЖЕНИЕ");
            GUI.Box(new Rect(Screen.width - 178, Screen.height - 150, 160, 120), "ПОВОРОТ КАМЕРЫ");
            GUI.color = Color.white;
        }
    }
}
