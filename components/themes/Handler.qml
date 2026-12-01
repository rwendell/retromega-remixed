import QtQuick 2.15

Item {
    property Item current: lightTheme;
    // the selected Controller Layout value, kept so the remapper can print
    // each physical button's own label even after a role has moved
    property string controllerLayout: 'switch';
    // true for both the Xbox and PlayStation layouts: they share the same
    // physical button positions and key events (see PlayStationButtons.qml),
    // so everything that depends on which button is where keys off this
    property bool xboxMode: false;
    // the Accent Color setting: 'default' keeps each theme's own accent
    property string accent: 'default';
    // Overscan Margin: the fraction of the screen's width and height left
    // empty on each side (0 = off). Applied by theme.qml's safe area
    property double overscan: 0;
    // Larger Tap Targets: bigger footer buttons and header icons, with
    // bigger hit areas around them. See footer/ and header/
    property bool largeTargets: false;
    property bool verticalMode: false;
    // true when Display Mode is set to Grid: the Game List screen shows a
    // multi-column grid of box art (see components/gameList/GameGrid.qml)
    // instead of List mode's single-column list + art preview. Mutually
    // exclusive with verticalMode - both are just parsed from the same
    // 'displayMode' setting value.
    property bool gridMode: false;
    // true when Display Mode is set to Gallery: the Game List screen shows
    // a horizontal coverflow of box art (see components/gameList/GameGallery.qml)
    // instead of List mode's single-column list + art preview. Mutually
    // exclusive with verticalMode/gridMode - all three are just parsed
    // from the same 'displayMode' setting value.
    property bool galleryMode: false;
    property double fontScale: 1.0;

    // Native port entries carry `x-native: true`, exposed by Pegasus as
    // game.extra.native. Presence is enough: only decomp entries set it.
    function isNative(game) {
        return !!game && !!game.extra && game.extra.native !== undefined;
    }

    // Remappable buttons: the six non-protected controls. Each maps to the
    // theme role it fires. Accept/cancel and the d-pad/analog stick are
    // deliberately absent - the theme never remaps navigation.
    readonly property var remapSources: ['details', 'filters', 'prevPage', 'nextPage', 'pageUp', 'pageDown'];
    readonly property var remapRoles: ['details', 'filters', 'prevPage', 'nextPage', 'pageUp', 'pageDown'];
    readonly property var defaultButtonMap: ({
        details: 'details', filters: 'filters',
        prevPage: 'prevPage', nextPage: 'nextPage',
        pageUp: 'pageUp', pageDown: 'pageDown'
    });
    // physical button -> role. A permutation, so every role has one button.
    property var buttonMap: defaultButtonMap;

    function sourceFor(role) {
        for (const source in buttonMap) {
            if (buttonMap[source] === role) return source;
        }
        return role;
    }

    function keyMatches(event, source) {
        switch (source) {
            case 'details': return api.keys.isDetails(event);
            case 'filters': return api.keys.isFilters(event);
            case 'prevPage': return api.keys.isPrevPage(event);
            case 'nextPage': return api.keys.isNextPage(event);
            case 'pageUp': return api.keys.isPageUp(event);
            case 'pageDown': return api.keys.isPageDown(event);
        }
        return false;
    }

    // The components call these instead of api.keys.is* directly, so a
    // remapped button still fires the action the footer now prints for it.
    function isDetails(event) { return keyMatches(event, sourceFor('details')); }
    function isFilters(event) { return keyMatches(event, sourceFor('filters')); }
    function isPrevPage(event) { return keyMatches(event, sourceFor('prevPage')); }
    function isNextPage(event) { return keyMatches(event, sourceFor('nextPage')); }
    function isPageUp(event) { return keyMatches(event, sourceFor('pageUp')); }
    function isPageDown(event) { return keyMatches(event, sourceFor('pageDown')); }

    function validButtonMap(map) {
        if (!map || typeof map !== 'object') return false;

        for (const source of remapSources) {
            if (remapRoles.indexOf(map[source]) === -1) return false;
        }

        for (const role of remapRoles) {
            let count = 0;
            for (const source of remapSources) {
                if (map[source] === role) count++;
            }
            if (count !== 1) return false;
        }

        return true;
    }

    function setButtonRole(source, role) {
        if (buttonMap[source] === undefined) return;
        if (buttonMap[source] === role) return;

        // swap with whichever button currently owns the target role, so the
        // mapping stays a permutation instead of leaving a role with two
        // buttons and another with none
        const targetSource = sourceFor(role);
        const next = {};
        for (const key in buttonMap) next[key] = buttonMap[key];
        next[source] = role;
        next[targetSource] = buttonMap[source];

        buttonMap = next;
        api.memory.set('buttonMap', JSON.stringify(buttonMap));
    }

    function resetButtonMap() {
        const next = {};
        for (const key in defaultButtonMap) next[key] = defaultButtonMap[key];
        buttonMap = next;
        api.memory.set('buttonMap', JSON.stringify(buttonMap));
    }

    function loadButtonMap() {
        let stored = api.memory.get('buttonMap');

        if (typeof stored === 'string') {
            try {
                stored = JSON.parse(stored);
            } catch (error) {
                stored = undefined;
            }
        }

        if (validButtonMap(stored)) buttonMap = stored;
    }

    function setFontScale() {
        const size = settings.get('fontSize');

        if (size === 'small') {
            fontScale = 0.5;
        } else if (size === 'medium') {
            fontScale = 0.75;
        } else {
            fontScale = 1.0;
        }
    }

    // every theme, by the value the Theme setting stores; the second field
    // says which palette the Accent Color setting uses on it
    readonly property var themesByName: ({
        'light': lightTheme, 'dark': darkTheme, 'black': blackTheme,
        'sapphire': sapphireTheme, 'ruby': rubyTheme, 'emerald': emeraldTheme,
        'amethyst': amethystTheme, 'amber': amberTheme, 'aquamarine': aquamarineTheme,
        'diamond': diamondTheme, 'latte': latteTheme, 'macchiato': macchiatoTheme
    });

    function setColorTheme(value) {
        current = themesByName[value] ?? lightTheme;
    }

    // Accent colours, one set per kind of background: the light theme gets
    // the deeper tones so they stay readable on white. Applied by assigning
    // each theme's own accentColor, which everything reads through
    // theme.current.accentColor, so no screen needs to know about this.
    readonly property var accentColorsLight: ({
        'blue': '#2f7bdb', 'green': '#2a9d6a', 'orange': '#d9731a', 'red': '#d03a33',
        'purple': '#7d4cdb', 'pink': '#d4489a', 'yellow': '#b8860b'
    });
    readonly property var accentColorsDark: ({
        'blue': '#5b9bf0', 'green': '#4cc38a', 'orange': '#f0953c', 'red': '#e5534b',
        'purple': '#a371f7', 'pink': '#e879b9', 'yellow': '#e3b341'
    });

    function setAccentColor(value) {
        accent = value ?? 'default';

        for (const name in themesByName) {
            const item = themesByName[name];
            const palette = item.isDark ? accentColorsDark : accentColorsLight;

            item.accentColor = palette[accent] ?? item.defaultAccent;
        }
    }

    function setOverscan(value) {
        const percent = parseInt(value);
        overscan = isNaN(percent) ? 0 : percent / 100;
    }

    function setLargeTargets(value) {
        largeTargets = value === true;
    }

    // note the two names in play here: "controllerLayout" is the setting the
    // user picks, while "buttonGuide" is the label map it selects, which the
    // footers read as theme.buttonGuide.accept/cancel/etc
    readonly property var guideItems: ({
        'switch': switchButtons, 'xbox': xboxButtons, 'playstation': playStationButtons
    });
    readonly property var buttonGuide: {
        const guide = guideItems[controllerLayout] ?? switchButtons;
        const label = function (role) {
            return guide[sourceFor(role)] ?? guide[role];
        };

        return {
            accept: guide.accept,
            cancel: guide.cancel,
            details: label('details'),
            filters: label('filters'),
            prevPage: label('prevPage'),
            nextPage: label('nextPage'),
            pageUp: label('pageUp'),
            pageDown: label('pageDown')
        };
    }

    function setControllerLayout(value) {
        controllerLayout = value;
        xboxMode = (value === 'xbox' || value === 'playstation');
    }

    function setVerticalMode(value) {
        verticalMode = (value === 'sidebar');
    }

    function setGridMode(value) {
        gridMode = (value === 'grid');
    }

    function setGalleryMode(value) {
        galleryMode = (value === 'gallery');
    }

    Component.onCompleted: {
        loadButtonMap();

        settings.addCallback('colorTheme', setColorTheme);
        settings.addCallback('controllerLayout', setControllerLayout);
        settings.addCallback('fontSize', setFontScale);
        settings.addCallback('accentColor', setAccentColor);
        settings.addCallback('overscan', setOverscan);
        settings.addCallback('largeTapTargets', setLargeTargets);
        settings.addCallback('displayMode', setVerticalMode);
        settings.addCallback('displayMode', setGridMode);
        settings.addCallback('displayMode', setGalleryMode);
    }

    LightTheme { id: lightTheme; }
    DarkTheme { id: darkTheme; }
    BlackTheme { id: blackTheme; }

    // the coloured themes: each is the Dark theme tinted from one hue
    GemTheme { id: sapphireTheme; hue: .60; saturation: .75; }
    GemTheme { id: rubyTheme; hue: .99; saturation: .72; accentLightness: .6; }
    GemTheme { id: emeraldTheme; hue: .40; saturation: .65; accentSaturation: .55; accentLightness: .54; }
    GemTheme { id: amethystTheme; hue: .76; saturation: .55; accentLightness: .68; }
    GemTheme { id: amberTheme; hue: .11; saturation: .8; accentLightness: .52; }
    GemTheme { id: aquamarineTheme; hue: .49; saturation: .7; accentSaturation: .55; accentLightness: .52; }

    // Diamond: the Light theme in cool silver, with slate-grey selection bars
    LightTheme {
        id: diamondTheme;

        bgColor: '#dde1e6';
        highlightColor: '#3a424c';
        blurTextColor: '#2b3138';
        readableTextColor: '#2b3138';
        detailsColor: '#2b3138';
        textInputBackgroundColor: '#cdd2d8';
        textInputBorderColor: '#aeb5bd';
        textInputPlaceholderColor: '#9aa2ab';
        footerCountColor: '#8a929c';
        defaultAccent: '#7a8ca0';
    }

    KissaLatte { id: latteTheme; }
    KissaMacchiato { id: macchiatoTheme; }

    SwitchButtons { id: switchButtons; }
    XboxButtons { id: xboxButtons; }
    PlayStationButtons { id: playStationButtons; }
}
