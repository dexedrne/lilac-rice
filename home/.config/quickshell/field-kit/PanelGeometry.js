.pragma library

function clampOffset(value, screenSize, panelSize) {
    return Math.max(0, Math.min(value, Math.max(0, screenSize - panelSize)));
}

function fitSize(desired, screenSize) {
    return Math.max(1, Math.min(desired, screenSize));
}

function dragRight(current, delta, screenSize, panelSize) {
    return clampOffset(current - delta, screenSize, panelSize);
}

function dragTop(current, delta, screenSize, panelSize) {
    return clampOffset(current + delta, screenSize, panelSize);
}
