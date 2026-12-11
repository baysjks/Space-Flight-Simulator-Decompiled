using System.Collections.Generic;
using UnityEngine;

namespace SFS.Input
{
    /// <summary>
    /// Minimal landscape virtual keyboard for the PC build. It injects key states into
    /// KeybindingsPC without changing the game's configured PC shortcuts.
    /// </summary>
    public sealed class VirtualKeyboardOverlay : MonoBehaviour
    {
        private sealed class KeyButton
        {
            public KeyCode key;
            public string label;
            public Rect rect;
            public KeyButton(KeyCode key, string label, Rect rect) { this.key = key; this.label = label; this.rect = rect; }
        }

        private static VirtualKeyboardOverlay instance;
        private static readonly HashSet<KeyCode> held = new HashSet<KeyCode>();
        private static readonly HashSet<KeyCode> pressed = new HashSet<KeyCode>();
        private static readonly HashSet<KeyCode> released = new HashSet<KeyCode>();
        private static readonly HashSet<int> capturedFingers = new HashSet<int>();
        private readonly List<KeyButton> buttons = new List<KeyButton>();
        private HashSet<KeyCode> previous = new HashSet<KeyCode>();
        private GUIStyle keyStyle;
        private GUIStyle smallStyle;
        private bool visible = true;
        private Rect toggleRect;
        private readonly HashSet<int> keyFingers = new HashSet<int>();

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.BeforeSceneLoad)]
        private static void Bootstrap()
        {
            if (instance != null) return;
            GameObject host = new GameObject("SFS Virtual Keyboard");
            DontDestroyOnLoad(host);
            instance = host.AddComponent<VirtualKeyboardOverlay>();
        }

        public static bool GetKey(KeyCode key) { return held.Contains(key); }
        public static bool GetKeyDown(KeyCode key) { return pressed.Contains(key); }
        public static bool GetKeyUp(KeyCode key) { return released.Contains(key); }

        // Called by InputManager before it routes a touch to the game's own touch UI.
        public static bool CaptureTouch(int fingerId, Vector2 screenPosition, bool ended)
        {
            if (ended) return capturedFingers.Remove(fingerId);
            if (capturedFingers.Contains(fingerId)) return true;
            if (instance == null) return false;
            if (instance.toggleRect.Contains(screenPosition))
            {
                instance.visible = !instance.visible;
                capturedFingers.Add(fingerId);
                return true;
            }
            if (instance.IsOnKeyboard(screenPosition))
            {
                capturedFingers.Add(fingerId);
                return true;
            }
            return false;
        }

        private void Update()
        {
            if (Application.platform != RuntimePlatform.Android && Application.platform != RuntimePlatform.IPhonePlayer)
            {
                held.Clear(); pressed.Clear(); released.Clear();
                return;
            }
            BuildLayout();
            HashSet<KeyCode> next = new HashSet<KeyCode>();
            Touch[] touches = UnityEngine.Input.touches;
            HashSet<int> alive = new HashSet<int>();
            for (int i = 0; i < touches.Length; i++)
            {
                Touch touch = touches[i];
                if (touch.phase == TouchPhase.Ended || touch.phase == TouchPhase.Canceled) continue;
                alive.Add(touch.fingerId);
                if (!visible) continue;
                // A finger only owns keys if it started on the keyboard (no accidental key
                // presses when a drag in the game world slides over a key).
                if (touch.phase == TouchPhase.Began && IsOnKeyboard(touch.position)) keyFingers.Add(touch.fingerId);
                if (!keyFingers.Contains(touch.fingerId)) continue;
                for (int b = 0; b < buttons.Count; b++)
                    if (buttons[b].rect.Contains(touch.position)) next.Add(buttons[b].key);
            }
            // Release everything belonging to fingers that vanished (no stuck keys).
            keyFingers.RemoveWhere(f => !alive.Contains(f));
            capturedFingers.RemoveWhere(f => !alive.Contains(f));
            if (!visible) keyFingers.Clear();
            pressed.Clear(); released.Clear();
            foreach (KeyCode key in next) if (!previous.Contains(key)) pressed.Add(key);
            foreach (KeyCode key in previous) if (!next.Contains(key)) released.Add(key);
            held.Clear(); foreach (KeyCode key in next) held.Add(key);
            previous = next;
        }

        private bool IsOnKeyboard(Vector2 position)
        {
            if (!visible) return false;
            for (int i = 0; i < buttons.Count; i++) if (buttons[i].rect.Contains(position)) return true;
            return false;
        }

        private void BuildLayout()
        {
            buttons.Clear();
            float scale = Mathf.Clamp(Screen.height / 720f, 0.72f, 1.35f);
            float size = 40f * scale;
            float gap = 4f * scale;
            float margin = 8f * scale;
            float step = size + gap;
            // Small always-available show/hide toggle on the left edge, vertically centred.
            toggleRect = new Rect(0f, Screen.height * 0.5f - size * 0.5f, size * 0.6f, size);
            if (!visible) { return; }

            // LEFT cluster (3 columns x 4 rows), bottom-left corner.
            float lx = margin, ly = margin;
            Add(KeyCode.LeftControl, "CTRL", lx,            ly,            size, size);
            Add(KeyCode.LeftShift,   "SHIFT", lx + step,    ly,            size, size);
            Add(KeyCode.M,           "M",     lx + 2*step,  ly,            size, size);
            Add(KeyCode.A, "A", lx,           ly + step,     size, size);
            Add(KeyCode.S, "S", lx + step,    ly + step,     size, size);
            Add(KeyCode.D, "D", lx + 2*step,  ly + step,     size, size);
            Add(KeyCode.Q, "Q", lx,           ly + 2*step,   size, size);
            Add(KeyCode.W, "W", lx + step,    ly + 2*step,   size, size);
            Add(KeyCode.E, "E", lx + 2*step,  ly + 2*step,   size, size);
            Add(KeyCode.R, "R", lx,           ly + 3*step,   size, size);
            Add(KeyCode.X, "X", lx + step,    ly + 3*step,   size, size);
            Add(KeyCode.Z, "Z", lx + 2*step,  ly + 3*step,   size, size);

            // RIGHT cluster (4 columns x 4 rows), bottom-right corner.
            float rx = Screen.width - margin - 4*size - 3*gap, ry = margin;
            Add(KeyCode.Space,  "SPACE", rx,            ry,          4*size + 3*gap, size);
            Add(KeyCode.Return, "ENTER", rx,            ry + step,   2*size + gap,   size);
            Add(KeyCode.C,      "C",     rx + 2*step,   ry + step,   size, size);
            Add(KeyCode.V,      "V",     rx + 3*step,   ry + step,   size, size);
            Add(KeyCode.Y,      "Y",     rx,            ry + 2*step, size, size);
            Add(KeyCode.Delete, "DEL",   rx + step,     ry + 2*step, size, size);
            Add(KeyCode.F5,     "F5",    rx + 2*step,   ry + 2*step, size, size);
            Add(KeyCode.F9,     "F9",    rx + 3*step,   ry + 2*step, size, size);
            Add(KeyCode.Comma,        ",", rx,          ry + 3*step, size, size);
            Add(KeyCode.Period,       ".", rx + step,   ry + 3*step, size, size);
            Add(KeyCode.LeftBracket,  "[", rx + 2*step, ry + 3*step, size, size);
            Add(KeyCode.RightBracket, "]", rx + 3*step, ry + 3*step, size, size);

            // Top-right utility strip.
            float ty = Screen.height - margin - size;
            Add(KeyCode.Escape, "ESC", Screen.width - margin - size,        ty, size, size);
            Add(KeyCode.F1,     "F1",  Screen.width - margin - size - step, ty, size, size);
        }

        private void Add(KeyCode key, string label, float x, float y, float width, float height)
        {
            // Unity screen coordinates start at the bottom-left; GUI coordinates start at the top-left.
            buttons.Add(new KeyButton(key, label, new Rect(x, y, width, height)));
        }

        private void OnGUI()
        {
            if (Application.platform != RuntimePlatform.Android && Application.platform != RuntimePlatform.IPhonePlayer) return;
            BuildLayout();
            if (keyStyle == null)
            {
                keyStyle = new GUIStyle(GUI.skin.box) { alignment = TextAnchor.MiddleCenter, fontStyle = FontStyle.Bold, fontSize = 15 };
                smallStyle = new GUIStyle(keyStyle) { fontSize = 10 };
            }
            Color old = GUI.color;
            GUI.color = new Color(1f, 1f, 1f, 0.22f);
            GUI.Box(new Rect(toggleRect.x, Screen.height - toggleRect.y - toggleRect.height, toggleRect.width, toggleRect.height), visible ? "<" : ">", keyStyle);
            for (int i = 0; i < buttons.Count; i++)
            {
                KeyButton b = buttons[i];
                Rect guiRect = new Rect(b.rect.x, Screen.height - b.rect.y - b.rect.height, b.rect.width, b.rect.height);
                GUI.color = held.Contains(b.key) ? new Color(0.55f, 0.8f, 1f, 0.58f) : new Color(1f, 1f, 1f, 0.27f);
                GUI.Box(guiRect, b.label, b.label.Length > 3 ? smallStyle : keyStyle);
            }
            // Native touch outside the keyboard is the mouse-like pointer: the game already
            // routes taps, holds and drags through its I_Touchable system. Show a tiny marker
            // while the finger is down without reserving a separate touchpad area.
            Touch[] activeTouches = UnityEngine.Input.touches;
            for (int i = 0; i < activeTouches.Length; i++)
            {
                Touch t = activeTouches[i];
                if (capturedFingers.Contains(t.fingerId)) continue;
                GUI.color = new Color(1f, 1f, 1f, 0.45f);
                GUI.Label(new Rect(t.position.x - 7f, Screen.height - t.position.y - 7f, 14f, 14f), "•");
            }
            GUI.color = old;
        }
    }
}
