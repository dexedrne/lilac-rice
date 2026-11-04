import QtQuick
import QtTest
import "../PanelGeometry.js" as PanelGeometry

TestCase {
    name: "PanelGeometry"

    function test_horizontal_drag_delta_tracks_pointer_and_stays_on_screen() {
        compare(PanelGeometry.dragRight(120, 50, 1920, 560), 70);
        compare(PanelGeometry.dragRight(12, 50, 1920, 560), 0);
        compare(PanelGeometry.dragRight(1300, -70, 1920, 560), 1360);
    }

    function test_vertical_drag_delta_tracks_pointer_and_stays_on_screen() {
        compare(PanelGeometry.dragTop(42, 60, 1200, 640), 102);
        compare(PanelGeometry.dragTop(12, -70, 1200, 640), 0);
        compare(PanelGeometry.dragTop(550, 60, 1200, 640), 560);
    }

    function test_resize_reclamps_saved_position() {
        compare(PanelGeometry.clampOffset(1200, 1920, 960), 960);
        compare(PanelGeometry.clampOffset(900, 640, 690), 0);
    }

    function test_panel_size_is_capped_to_screen() {
        compare(PanelGeometry.fitSize(920, 800), 800);
        compare(PanelGeometry.fitSize(560, 1200), 560);
    }
}
