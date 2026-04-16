Based on your requirements, I will implement a two-way binding mechanism for the visibility control of the plotbar component.

**Plan:**

1.  **Add `show` Prop**:
    -   Define a `show` prop (type: Boolean, default: true) to accept the visibility state from the low-code platform.

2.  **Internal State Management**:
    -   Create an internal data property `visible` to manage the component's visibility.
    -   Initialize `visible` based on the `show` prop.
    -   Add a watcher for the `show` prop to update `visible` when the parent changes it.

3.  **Two-Way Binding (Sync)**:
    -   When the internal `visible` state changes (e.g., via the close button), emit an `update:show` event to notify the parent platform to update its state. This supports the `.sync` modifier if used by the platform, or manual listening.

4.  **Add Close Button**:
    -   Add a close button (icon or text "X") to the toolbar UI.
    -   Bind its click event to a method that sets `visible` to `false` and emits the update event.

5.  **Visibility Control**:
    -   Use `v-if` or `v-show` on the root element or the toolbar container, bound to the `visible` state.

**Code Changes:**
-   **File**: `src/components/cesium/ss-cesium-yingji-plotbar/ss-cesium-yingji-plotbar.vue`
-   **Template**: Add close button and `v-if="visible"`.
-   **Script**: Add `show` prop, `visible` data, watchers, and close handler.
-   **Style**: Add styles for the close button to match the dark theme.
