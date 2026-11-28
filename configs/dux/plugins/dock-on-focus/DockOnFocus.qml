pragma ComponentBehavior: Bound

import QtQuick
import qs.Services

Item {
    id: root

    property var surfaceContext: null
    readonly property bool listens: CompositorService.isNiri && !SessionService.locked
        && surfaceContext?.kind === "dock" && surfaceContext.config?.enabled === true
        && (surfaceContext.config.autoHide || surfaceContext.config.smartAutoHide)
    readonly property bool canReveal: listens && NiriService.currentOutput !== ""
        && surfaceContext.screen?.name === NiriService.currentOutput
    readonly property bool interactionActive: canReveal && revealTimer.running
    property string trackedWorkspace: ""
    property var tilePositions: ({})

    visible: false

    onCanRevealChanged: {
        if (canReveal) {
            Qt.callLater(root.checkWindowOrder);
        } else {
            trackedWorkspace = "";
            tilePositions = {};
            revealTimer.stop();
        }
    }

    function reveal(): void {
        if (canReveal)
            revealTimer.restart();
    }

    function checkWindowOrder(): void {
        if (!canReveal)
            return;
        const workspace = NiriService.focusedWorkspaceId;
        const positions = {};
        let reordered = false;
        for (const window of NiriService.windows) {
            const tile = window.layout?.pos_in_scrolling_layout;
            if (!workspace || String(window.workspace_id) !== workspace || !tile)
                continue;
            const position = tile.join(":");
            const previous = tilePositions[window.id];
            if (workspace === trackedWorkspace && previous !== undefined && previous !== position)
                reordered = true;
            positions[window.id] = position;
        }
        trackedWorkspace = workspace;
        tilePositions = positions;
        if (reordered)
            reveal();
    }

    Timer {
        id: revealTimer
        interval: 800
    }

    Connections {
        target: root.listens ? NiriService : null

        function onLastFocusedWindowIdChanged(): void {
            Qt.callLater(root.reveal);
        }

        function onFocusedWorkspaceIdChanged(): void {
            Qt.callLater(root.checkWindowOrder);
            Qt.callLater(root.reveal);
        }

        function onWindowsChanged(): void {
            Qt.callLater(root.checkWindowOrder);
        }
    }
}
