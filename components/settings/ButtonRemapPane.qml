import QtQuick 2.15

// Slide-in panel for remapping the six non-protected buttons. Accept/cancel
// and the d-pad/analog stick are not listed: navigation always stays where
// the pad puts it, so only the action buttons move. Changes save immediately
// to api.memory as 'buttonMap' (global) or 'buttonMapsByCollection' (one
// override per system).
Item {
    id: remapRoot;

    property bool open: false;
    // false = All systems, true = the collection currently being browsed
    property bool scopeCollection: false;

    readonly property var sources: theme.remapSources;
    readonly property var rows: [{ scope: true }].concat(
        theme.remapSources.map(function (source) { return { scope: false, source: source }; })
    );
    readonly property var roleLabels: ({
        details: 'Favorite / More',
        filters: 'Settings / Art',
        prevPage: 'Jump Back',
        nextPage: 'Jump Forward',
        pageUp: 'Details',
        pageDown: 'Search'
    });

    property double itemHeight: {
        return remapListView.height * .12 * theme.fontScale;
    }
    readonly property double headerHeight: (height - 24) * .12 * theme.fontScale * .62;
    readonly property var psLabels: ({
        'ps:cross': 'Cross', 'ps:circle': 'Circle',
        'ps:square': 'Square', 'ps:triangle': 'Triangle'
    });

    function buttonLabel(source) {
        const guide = theme.guideItems[theme.controllerLayout] ?? theme.guideItems['switch'];
        const label = guide[source] ?? source;
        return psLabels[label] ?? label;
    }

    function scopeLabel() {
        return scopeCollection && theme.activeCollection !== ''
            ? 'This system (' + theme.activeCollection + ')'
            : 'All systems';
    }

    function load() {
        scopeCollection = theme.activeCollection !== '';
        remapListView.currentIndex = 0;
        remapListView.positionViewAtBeginning();
    }

    function moveCurrent(step) {
        const index = Math.max(0, Math.min(rows.length - 1, remapListView.currentIndex + step));
        if (index === remapListView.currentIndex) return false;

        remapListView.currentIndex = index;
        return true;
    }

    function toggleScope() {
        if (theme.activeCollection === '') {
            scopeCollection = false;
            return;
        }
        scopeCollection = !scopeCollection;
    }

    // cycle the highlighted button through the roles; setButtonRole swaps
    // with the button that currently owns the role
    function cycleRole(step) {
        const row = rows[remapListView.currentIndex];
        if (row === undefined) return;
        if (row.scope) {
            toggleScope();
            return;
        }

        const source = row.source;
        const role = theme.activeButtonMap[source];
        const index = theme.remapRoles.indexOf(role);
        const next = theme.remapRoles[(index + step + theme.remapRoles.length) % theme.remapRoles.length];

        if (scopeCollection && theme.activeCollection !== '') {
            theme.setCollectionButtonRole(theme.activeCollection, source, next);
        } else {
            theme.setButtonRole(source, next);
        }
    }

    Rectangle {
        color: theme.current.bgColor;
        anchors.fill: parent;
    }

    Rectangle {
        width: 1;
        color: theme.current.dividerColor;
        opacity: 0.7;

        anchors {
            top: parent.top;
            bottom: parent.bottom;
            left: parent.left;
        }
    }

    SettingsSectionHeader {
        title: 'Remap Buttons';
        height: remapRoot.headerHeight;

        anchors {
            top: parent.top;
            left: parent.left;
            leftMargin: 20;
            right: parent.right;
            rightMargin: 20;
        }
    }

    Text {
        id: note;

        text: 'A/B and navigation stay fixed.';
        color: theme.current.blurTextColor;
        opacity: 0.6;
        elide: Text.ElideRight;

        font {
            pixelSize: remapRoot.height * .032 * theme.fontScale;
            letterSpacing: -0.2;
            bold: true;
        }

        anchors {
            top: parent.top;
            topMargin: 12 + remapRoot.headerHeight;
            left: parent.left;
            leftMargin: 20;
            right: parent.right;
            rightMargin: 20;
        }
    }

    ListView {
        id: remapListView;

        model: remapRoot.rows;
        delegate: remapDelegate;
        clip: true;
        highlightMoveDuration: 0;
        preferredHighlightBegin: itemHeight - 12;
        preferredHighlightEnd: height - (itemHeight + 12);
        highlightRangeMode: ListView.ApplyRange;

        anchors {
            left: parent.left;
            leftMargin: 20;
            top: note.bottom;
            topMargin: 8;
            bottom: parent.bottom;
            bottomMargin: 12;
            right: parent.right;
            rightMargin: 20;
        }

        highlight: Rectangle {
            color: theme.current.highlightColor;
            radius: 0;
            width: remapListView.width;

            Rectangle {
                width: 4;
                color: theme.current.accentColor;

                anchors {
                    left: parent.left;
                    top: parent.top;
                    bottom: parent.bottom;
                }
            }
        }
    }

    Component {
        id: remapDelegate;

        Item {
            width: remapListView.width;
            height: Math.max(1, remapRoot.itemHeight);

            readonly property bool isCurrent: remapListView.currentIndex === index;

            Text {
                id: buttonName;

                text: modelData.scope ? 'Apply to' : remapRoot.buttonLabel(modelData.source);
                verticalAlignment: Text.AlignVCenter;
                color: isCurrent ? theme.current.focusTextColor : theme.current.blurTextColor;
                height: parent.height;

                font {
                    pixelSize: parent.height * .4;
                    letterSpacing: -0.3;
                    bold: true;
                }

                anchors {
                    left: parent.left;
                    leftMargin: 20;
                    right: actionName.left;
                    rightMargin: 12;
                }
            }

            Text {
                id: actionName;

                text: modelData.scope
                    ? remapRoot.scopeLabel()
                    : (remapRoot.roleLabels[theme.activeButtonMap[modelData.source]] ?? '');
                verticalAlignment: Text.AlignVCenter;
                horizontalAlignment: Text.AlignRight;
                color: theme.current.accentColor;
                height: parent.height;

                font {
                    pixelSize: parent.height * .34;
                    letterSpacing: -0.3;
                    bold: true;
                }

                anchors {
                    right: parent.right;
                    rightMargin: 20;
                }
            }
        }
    }
}
