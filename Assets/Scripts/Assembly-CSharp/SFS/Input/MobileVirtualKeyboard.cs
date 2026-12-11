using System.Collections.Generic;
using UnityEngine;

namespace SFS.Input
{
    /// <summary>
    /// Lightweight on-screen keyboard for the original PC keybindings.
    /// It does not replace the game's controls; it feeds virtual key states
    /// into KeybindingsPC.Key while the original touch UI remains available.
    /// </summary>
    [DefaultExecutionOrder(-10000)]
    public sealed class MobileVirtualKeyboard : MonoBehaviour
    {
        private struct ButtonSpec
        {
            public KeyCode key;
            public string label;
            public Rect rect;
            public int action; // 0 = key, 1 = next page, 2 = toggle visibility
        }

        private static readonly HashSet<KeyCode> heldKeys = new HashSet<KeyCode>();
        private static readonly Dictionary<KeyCode, int> downFrames = new Dictionary<KeyCode, int>();
        private static readonly Dictionary<KeyCode, int> upFrames = new Dictionary<KeyCode, int>();
        private static readonly HashSet<int> consumedTouches = new HashSet<int>();
        private readonly HashSet<int> pendingConsumedRelease = new HashSet<int>();

        private readonly Dictionary<int, KeyCode> keyTouches = new Dictionary<int, KeyCode>();
        private readonly Dictionary<int, int> actionTouches = new Dictionary<int, int>();
        private bool visible = true;
        private int page;
        private Vector2 lastPointer;
        private bool showPointer;
        private GUIStyle keyStyle;
        private GUIStyle smallStyle;

        public static bool IsHeld(KeyCode key) { return heldKeys.Contains(key); }
        public static bool WasPressed(KeyCode key)
        {
            int frame;
            return downFrames.TryGetValue(key, out frame) && frame == Time.frameCount;
        }
        public static bool WasReleased(KeyCode key)
        {
            int frame;
            return upFrames.TryGetValue(key, out frame) && frame == Time.frameCount;
        }
        public static bool IsTouchConsumed(int fingerId) { return consumedTouches.Contains(fingerId); }

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        private static void Create()
        {
            if (Application.platform != RuntimePlatform.Android && Application.platform != RuntimePlatform.IPhonePlayer)
                return;
            if (FindObjectOfType<MobileVirtualKeyboard>() != null)
                return;
            GameObject go = new GameObject("SFS Mobile Virtual Keyboard");
            DontDestroyOnLoad(go);
            go.AddComponent<MobileVirtualKeyboard>();
        }

        private void Update()
        {
            if (Application.platform != RuntimePlatform.Android && Application.platform != RuntimePlatform.IPhonePlayer)
                return;

            Touch[] touches = UnityEngine.Input.touches;
            for (int i = 0; i < touches.Length; i++)
            {
                Touch touch = touches[i];
                int id = touch.fingerId;

                if (touch.phase == TouchPhase.Began)
                {
                    ButtonSpec hit;
                    if (TryHitButton(touch.position, out hit))
                    {
                        consumedTouches.Add(id);
                        if (hit.action == 0)
                        {
                            keyTouches[id] = hit.key;
                            SetKey(hit.key, true);
                        }
                        else
                        {
                            actionTouches[id] = hit.action;
                            if (hit.action == 1) page = 1 - page;
                            if (hit.action == 2) visible = !visible;
                        }
                    }
                    else
                    {
                        lastPointer = touch.position;
                        showPointer = true;
                    }
                }
                else if (keyTouches.ContainsKey(id))
                {
                    if (touch.phase == TouchPhase.Ended || touch.phase == TouchPhase.Canceled)
                    {
                        KeyCode key = keyTouches[id];
                        keyTouches.Remove(id);
                        bool stillHeld = false;
                        foreach (KeyCode other in keyTouches.Values)
                            if (other == key) { stillHeld = true; break; }
                        if (!stillHeld) SetKey(key, false);
                        // Keep the finger consumed until LateUpdate. InputManager runs
                        // later in Update and must also ignore this Ended/Canceled frame.
                        pendingConsumedRelease.Add(id);
                    }
                }
                else if (actionTouches.ContainsKey(id))
                {
                    if (touch.phase == TouchPhase.Ended || touch.phase == TouchPhase.Canceled)
                    {
                        actionTouches.Remove(id);
                        // Defer un-consuming until InputManager has processed this frame.
                        pendingConsumedRelease.Add(id);
                    }
                }
                else if (touch.phase == TouchPhase.Moved || touch.phase == TouchPhase.Stationary)
                {
                    lastPointer = touch.position;
                    showPointer = true;
                }
            }
        }

        private void LateUpdate()
        {
            // InputManager processes touches during Update. Releasing consumed IDs
            // here prevents virtual-key Ended/Canceled touches leaking into the game.
            foreach (int id in pendingConsumedRelease)
                consumedTouches.Remove(id);
            pendingConsumedRelease.Clear();
        }

        private void OnApplicationFocus(bool hasFocus)
        {
            if (!hasFocus) ResetVirtualInput();
        }

        private void OnApplicationPause(bool paused)
        {
            if (paused) ResetVirtualInput();
        }

        private void ResetVirtualInput()
        {
            foreach (KeyCode key in keyTouches.Values)
                SetKey(key, false);
            keyTouches.Clear();
            actionTouches.Clear();
            pendingConsumedRelease.Clear();
            consumedTouches.Clear();
        }

        private static void SetKey(KeyCode key, bool down)
        {
            if (down)
            {
                if (heldKeys.Add(key)) downFrames[key] = Time.frameCount;
            }
            else
            {
                if (heldKeys.Remove(key)) upFrames[key] = Time.frameCount;
            }
        }

        private bool TryHitButton(Vector2 screenPosition, out ButtonSpec hit)
        {
            hit = new ButtonSpec();
            Vector2 gui = new Vector2(screenPosition.x, Screen.height - screenPosition.y);
            if (!visible)
            {
                Rect show = new Rect(Screen.width - 58f, Screen.height - 52f, 48f, 38f);
                if (show.Contains(gui)) { hit.action = 2; return true; }
                return false;
            }

            List<ButtonSpec> buttons = BuildLayout();
            for (int i = 0; i < buttons.Count; i++)
            {
                if (buttons[i].rect.Contains(gui))
                {
                    hit = buttons[i];
                    return true;
                }
            }
            return false;
        }

        private List<ButtonSpec> BuildLayout()
        {
            float w = Screen.width;
            float h = Screen.height;
            float size = Mathf.Clamp(w * 0.052f, 42f, 66f);
            float gap = size * 0.12f;
            float bottom = h - size * 2.35f;
            float left = size * 0.28f;
            float right = w - (size * 3f + gap * 2f) - size * 0.28f;
            List<ButtonSpec> b = new List<ButtonSpec>();

            // Left-side controls: the original build/flight directional keys,
            // rotation keys, and throttle modifiers.
            Add(b, KeyCode.W, "W", left + size + gap, bottom - size - gap, size);
            Add(b, KeyCode.A, "A", left, bottom, size);
            Add(b, KeyCode.S, "S", left + size + gap, bottom, size);
            Add(b, KeyCode.D, "D", left + (size + gap) * 2f, bottom, size);
            Add(b, KeyCode.Q, "Q", left, bottom - size - gap, size);
            Add(b, KeyCode.E, "E", left + (size + gap) * 2f, bottom - size - gap, size);
            Add(b, KeyCode.LeftControl, "CTRL", left, bottom + size + gap, size);
            Add(b, KeyCode.LeftShift, "SHIFT", left + size + gap, bottom + size + gap, size);

            // Right-side primary flight controls.
            if (page == 0)
            {
                Add(b, KeyCode.Space, "SPACE", right, bottom - size - gap, size * 2f + gap);
                Add(b, KeyCode.Return, "ENTER", right + (size + gap) * 2f, bottom - size - gap, size);
                Add(b, KeyCode.R, "R", right, bottom, size);
                Add(b, KeyCode.X, "X", right + size + gap, bottom, size);
                Add(b, KeyCode.Z, "Z", right + (size + gap) * 2f, bottom, size);
                Add(b, KeyCode.M, "M", right, bottom + size + gap, size);
            }

            // Secondary page keeps the less frequent PC shortcuts available.
            if (page == 1)
            {
                float utilityTop = h - size * 5.65f;
                Add(b, KeyCode.A, "A", right, utilityTop, size);
                Add(b, KeyCode.C, "C", right + size + gap, utilityTop, size);
                Add(b, KeyCode.V, "V", right + (size + gap) * 2f, utilityTop, size);
                Add(b, KeyCode.D, "D", right, utilityTop + size + gap, size);
                Add(b, KeyCode.Y, "Y", right + size + gap, utilityTop + size + gap, size);
                Add(b, KeyCode.Delete, "DEL", right + (size + gap) * 2f, utilityTop + size + gap, size);
                Add(b, KeyCode.F1, "F1", right, utilityTop + (size + gap) * 2f, size);
                Add(b, KeyCode.F5, "F5", right + size + gap, utilityTop + (size + gap) * 2f, size);
                Add(b, KeyCode.F9, "F9", right + (size + gap) * 2f, utilityTop + (size + gap) * 2f, size);
                Add(b, KeyCode.LeftBracket, "[", right, utilityTop + (size + gap) * 3f, size);
                Add(b, KeyCode.RightBracket, "]", right + size + gap, utilityTop + (size + gap) * 3f, size);
                Add(b, KeyCode.Comma, ",", right + (size + gap) * 2f, utilityTop + (size + gap) * 3f, size);
                Add(b, KeyCode.Period, ".", right, utilityTop + (size + gap) * 4f, size);
                Add(b, KeyCode.Escape, "ESC", right + size + gap, utilityTop + (size + gap) * 4f, size);
                Add(b, KeyCode.Z, "Z", right + (size + gap) * 2f, utilityTop + (size + gap) * 4f, size);
            }
            AddAction(b, page == 0 ? "MORE" : "MAIN", 1, w - size * 1.45f, size * 0.20f, size * 1.20f);
            AddAction(b, "HIDE", 2, size * 0.25f, size * 0.20f, size * 1.20f);
            return b;
        }

        private static void Add(List<ButtonSpec> list, KeyCode key, string label, float x, float y, float size)
        {
            list.Add(new ButtonSpec { key = key, label = label, rect = new Rect(x, y, size, size), action = 0 });
        }

        private static void AddAction(List<ButtonSpec> list, string label, int action, float x, float y, float width)
        {
            list.Add(new ButtonSpec { key = KeyCode.None, label = label, rect = new Rect(x, y, width, width * 0.62f), action = action });
        }

        private void OnGUI()
        {
            if (Application.platform != RuntimePlatform.Android && Application.platform != RuntimePlatform.IPhonePlayer)
                return;
            if (keyStyle == null)
            {
                keyStyle = new GUIStyle(GUI.skin.button);
                keyStyle.alignment = TextAnchor.MiddleCenter;
                keyStyle.fontSize = Mathf.Clamp(Screen.width / 90, 10, 17);
                keyStyle.fontStyle = FontStyle.Bold;
                keyStyle.normal.textColor = Color.white;
                keyStyle.hover.textColor = Color.white;
                smallStyle = new GUIStyle(keyStyle);
                smallStyle.fontSize = Mathf.Clamp(Screen.width / 115, 9, 13);
            }

            Color old = GUI.color;
            if (!visible)
            {
                GUI.color = new Color(1f, 1f, 1f, 0.34f);
                GUI.Box(new Rect(Screen.width - 58f, Screen.height - 52f, 48f, 38f), "KEY");
                GUI.color = old;
                return;
            }

            List<ButtonSpec> buttons = BuildLayout();
            for (int i = 0; i < buttons.Count; i++)
            {
                ButtonSpec button = buttons[i];
                bool down = button.action == 0 && IsHeld(button.key);
                GUI.color = new Color(1f, 1f, 1f, down ? 0.58f : 0.27f);
                GUI.Box(button.rect, GUIContent.none);
                GUI.color = new Color(1f, 1f, 1f, 0.92f);
                GUI.Label(button.rect, button.label, button.label.Length > 3 ? smallStyle : keyStyle);
            }
            GUI.color = old;

            // Small visual pointer hint: gameplay/UI still receives the original
            // InputManager touch coordinates; no large virtual touchpad is used.
            if (showPointer && keyTouches.Count == 0)
            {
                Vector2 p = new Vector2(lastPointer.x, Screen.height - lastPointer.y);
                GUI.color = new Color(1f, 1f, 1f, 0.45f);
                GUI.Box(new Rect(p.x - 4f, p.y - 4f, 8f, 8f), GUIContent.none);
                GUI.color = old;
            }
        }

        private void OnDestroy()
        {
            ResetVirtualInput();
        }
    }
}
