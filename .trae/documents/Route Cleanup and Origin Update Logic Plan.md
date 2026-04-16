Based on your requirements, I have prepared the following plan to update the route planning logic:

1.  **Clear Route on Dialog Close**:
    -   Add a `before-close` event handler or listen to the `close` event of the `el-dialog`.
    -   In this handler, execute the logic to clear the route from the map (using `layer.clear()` or similar).

2.  **Handle Origin Updates**:
    -   Modify the `watch` for `config`.
    -   Check if `newVal.origin` is different from `oldVal.origin`.
    -   If the **origin has changed**:
        -   Close the route planning dialog (`dialogVisible = false`).
        -   Clear the existing route from the map.
        -   Reset `routeResults` cache.
        -   **Do not** automatically trigger a new route planning (as per your implication that the scope needs reset first).
    -   If only the **destination has changed** (and origin remains same):
        -   Continue with the existing logic: clear cache and automatically update the route.

3.  **Implementation Details**:
    -   I will update the `watch: { config: ... }` block in `ss-cesium-yingji-line.vue`.
    -   I will add a method `handleClose` to handle dialog closing cleanup.

I will proceed with these changes once you confirm.
