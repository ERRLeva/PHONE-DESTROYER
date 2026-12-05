using UnityEngine;

namespace PhoneDestroyer
{
    [RequireComponent(typeof(Rigidbody), typeof(Collider))]
    public class PhoneInteractable : MonoBehaviour
    {
        [SerializeField] private string displayName = "PHONE DESTROYER prototype phone";
        public string DisplayName => displayName;
        public Rigidbody Body { get; private set; }

        private void Awake()
        {
            Body = GetComponent<Rigidbody>();
            Body.mass = 0.22f;
            Body.collisionDetectionMode = CollisionDetectionMode.Continuous;
            Body.interpolation = RigidbodyInterpolation.Interpolate;
        }
    }
}
