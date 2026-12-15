/**
 * Coffee Store — Figma Plugin API Migration Script
 * Converts an existing theme/color variable collection into a unified
 * Light & Dark `Theme` collection while preserving existing node bindings.
 *
 * Compatible with:
 *  - Figma Desktop Development Plugins
 *  - Figma Scripter Plugin
 *  - Figma MCP `use_figma`
 */
(async () => {
  const DRY_RUN = false;

  const hexToRgb = (hex, alpha = 1) => {
    const clean = hex.replace('#', '').trim();
    const r = parseInt(clean.slice(0, 2), 16) / 255;
    const g = parseInt(clean.slice(2, 4), 16) / 255;
    const b = parseInt(clean.slice(4, 6), 16) / 255;
    return { r, g, b, a: alpha };
  };

  const normalizeName = (name) =>
    String(name || '')
      .toLowerCase()
      .replace(/([a-z0-9])([A-Z])/g, '$1/$2')
      .replace(/[\s._-]+/g, '/')
      .replace(/\/+/g, '/')
      .replace(/^\/|\/$/g, '');

  const BASE_LIGHT = {
    primary: '#A15E17',
    accent: '#B84A24',
    background: '#F7F3ED',
    surface: '#FFFFFF',
    onSurface: '#1C1917',
    onPrimary: '#FFFFFF',
  };

  const BASE_DARK = {
    primary: '#D99B52',
    accent: '#C85A32',
    background: '#111010',
    surface: '#1C1A19',
    onSurface: '#F5F2EE',
    onPrimary: '#111010',
  };

  const buildColorTokens = (base) => ({
    // 6 Base Tokens
    'color/primary': hexToRgb(base.primary, 1),
    'color/accent': hexToRgb(base.accent, 1),
    'color/background': hexToRgb(base.background, 1),
    'color/surface': hexToRgb(base.surface, 1),
    'color/on-surface': hexToRgb(base.onSurface, 1),
    'color/on-primary': hexToRgb(base.onPrimary, 1),

    // 12 Opacity-Derived Tokens
    'text/primary': hexToRgb(base.onSurface, 1.0),
    'text/secondary': hexToRgb(base.onSurface, 0.64),
    'text/hint': hexToRgb(base.onSurface, 0.4),
    'icon/inactive': hexToRgb(base.onSurface, 0.4),
    'border/default': hexToRgb(base.onSurface, 0.12),
    'divider/default': hexToRgb(base.onSurface, 0.12),
    'fill/subtle': hexToRgb(base.onSurface, 0.06),
    'primary/soft': hexToRgb(base.primary, 0.12),
    'primary/disabled': hexToRgb(base.primary, 0.38),
    'accent/soft': hexToRgb(base.accent, 0.16),
    'on-primary/muted': hexToRgb(base.onPrimary, 0.72),
    'bar/translucent': hexToRgb(base.background, 0.9),

    // 6 Platform Status Tokens (shared across modes)
    'status/success': hexToRgb('#2E7D5B', 1.0),
    'status/success-soft': hexToRgb('#2E7D5B', 0.14),
    'status/warning': hexToRgb('#D97706', 1.0),
    'status/warning-soft': hexToRgb('#D97706', 0.14),
    'status/danger': hexToRgb('#C53B3B', 1.0),
    'status/danger-soft': hexToRgb('#C53B3B', 0.14),
  });

  const COLOR_ALIASES = {
    'color/primary': ['color/primary', 'primary'],
    'color/accent': ['color/accent', 'accent'],
    'color/background': ['color/background', 'background', 'bg'],
    'color/surface': ['color/surface', 'surface'],
    'color/on-surface': ['color/on/surface', 'on/surface', 'onsurface'],
    'color/on-primary': ['color/on/primary', 'on/primary', 'onprimary'],
    'text/primary': ['text/primary', 'color/text/primary'],
    'text/secondary': ['text/secondary', 'color/text/secondary'],
    'text/hint': ['text/hint', 'color/text/hint'],
    'icon/inactive': ['icon/inactive', 'color/icon/inactive'],
    'border/default': ['border/default', 'border', 'color/border'],
    'divider/default': ['divider/default', 'divider', 'color/divider'],
    'fill/subtle': ['fill/subtle', 'subtle/fill', 'color/subtle/fill'],
    'primary/soft': ['primary/soft', 'color/primary/soft'],
    'primary/disabled': ['primary/disabled', 'color/primary/disabled'],
    'accent/soft': ['accent/soft', 'color/accent/soft'],
    'on-primary/muted': ['on/primary/muted', 'color/on/primary/muted'],
    'bar/translucent': ['bar/translucent', 'color/bar/translucent'],
    'status/success': ['status/success', 'color/status/success'],
    'status/success-soft': ['status/success/soft', 'color/status/success/soft'],
    'status/warning': ['status/warning', 'color/status/warning'],
    'status/warning-soft': ['status/warning/soft', 'color/status/warning/soft'],
    'status/danger': ['status/danger', 'color/status/danger'],
    'status/danger-soft': ['status/danger/soft', 'color/status/danger/soft'],
  };

  const STRING_TOKENS = {
    'typography/display-family': {
      aliases: ['typography/display/family', 'font/display', 'display/font/family'],
      dark: 'Fraunces',
      light: 'Fraunces',
    },
    'typography/body-family': {
      aliases: ['typography/body/family', 'font/body', 'body/font/family'],
      dark: 'Plus Jakarta Sans',
      light: 'Plus Jakarta Sans',
    },
  };

  const FLOAT_TOKENS = {
    'radius/card': {
      aliases: ['radius/card', 'card/radius'],
      dark: 16,
      light: 16,
    },
    'radius/button': {
      aliases: ['radius/button', 'button/radius'],
      dark: 999,
      light: 999,
    },
    'radius/chip': {
      aliases: ['radius/chip', 'chip/radius'],
      dark: 999,
      light: 999,
    },
  };

  const lightColors = buildColorTokens(BASE_LIGHT);
  const darkColors = buildColorTokens(BASE_DARK);

  const collections = await figma.variables.getLocalVariableCollectionsAsync();
  const allVariables = await figma.variables.getLocalVariablesAsync();

  const isThemeCollection = (col) => {
    const colName = col.name.toLowerCase();
    const modeNames = col.modes.map((m) => m.name.toLowerCase());
    const hasKnownMode = modeNames.some(
      (n) => n.includes('dark') || n.includes('light') || n.includes('partner')
    );
    const hasKnownName =
      colName.includes('theme') ||
      colName.includes('partner') ||
      colName.includes('color') ||
      colName.includes('brand') ||
      colName.includes('token');
    const colVars = allVariables.filter((v) => v.variableCollectionId === col.id);
    const hasBaseVar = colVars.some((v) => {
      const norm = normalizeName(v.name);
      return (
        norm.endsWith('primary') ||
        norm.endsWith('background') ||
        norm.endsWith('surface')
      );
    });
    return hasKnownMode || hasKnownName || hasBaseVar;
  };

  let collection = collections.find(isThemeCollection);
  let createdCollection = false;

  if (!collection) {
    if (!DRY_RUN) {
      collection = figma.variables.createVariableCollection('Theme');
    } else {
      collection = { id: 'dry-run', name: 'Theme', modes: [{ modeId: 'm0', name: 'Mode 1' }], variableIds: [] };
    }
    createdCollection = true;
  } else if (!DRY_RUN && collection.name !== 'Theme') {
    collection.name = 'Theme';
  }

  // Resolve or create Dark & Light modes in-place
  let darkMode = collection.modes.find((m) =>
    m.name.toLowerCase().includes('dark')
  );
  let lightMode = collection.modes.find((m) =>
    m.name.toLowerCase().includes('light')
  );

  if (!darkMode && collection.modes.length > 0) {
    darkMode = collection.modes.find((m) => m !== lightMode) || collection.modes[0];
  }
  if (!lightMode && collection.modes.length > 1) {
    lightMode = collection.modes.find((m) => m !== darkMode);
  }

  if (!DRY_RUN) {
    if (darkMode && darkMode.name !== 'Dark') {
      collection.renameMode(darkMode.modeId, 'Dark');
    }
    if (lightMode) {
      if (lightMode.name !== 'Light') {
        collection.renameMode(lightMode.modeId, 'Light');
      }
    } else {
      const newLightId = collection.addMode('Light');
      lightMode = { modeId: newLightId, name: 'Light' };
    }
  } else if (!lightMode) {
    lightMode = { modeId: 'dry-light', name: 'Light' };
  }

  const colVars = createdCollection
    ? []
    : allVariables.filter((v) => v.variableCollectionId === collection.id);

  const findExistingVariable = (aliases, resolvedType) => {
    const normalizedAliases = aliases.map(normalizeName);
    return colVars.find((v) => {
      if (v.resolvedType !== resolvedType) return false;
      const norm = normalizeName(v.name);
      return normalizedAliases.some(
        (alias) => norm === alias || norm.endsWith('/' + alias)
      );
    });
  };

  const report = {
    dryRun: DRY_RUN,
    collection: 'Theme',
    createdCollection,
    modes: { dark: darkMode.modeId, light: lightMode.modeId },
    updated: [],
    created: [],
  };

  const upsertVariable = (canonicalName, aliases, type, darkVal, lightVal) => {
    const existing = findExistingVariable(aliases, type);
    if (existing) {
      report.updated.push(`${existing.name} -> ${canonicalName}`);
      if (!DRY_RUN) {
        if (existing.name !== canonicalName) {
          existing.name = canonicalName;
        }
        existing.setValueForMode(darkMode.modeId, darkVal);
        existing.setValueForMode(lightMode.modeId, lightVal);
      }
    } else {
      report.created.push(canonicalName);
      if (!DRY_RUN) {
        const variable = figma.variables.createVariable(
          canonicalName,
          collection,
          type
        );
        variable.setValueForMode(darkMode.modeId, darkVal);
        variable.setValueForMode(lightMode.modeId, lightVal);
      }
    }
  };

  for (const [tokenName, darkVal] of Object.entries(darkColors)) {
    const lightVal = lightColors[tokenName];
    const aliases = COLOR_ALIASES[tokenName] || [tokenName];
    upsertVariable(tokenName, aliases, 'COLOR', darkVal, lightVal);
  }

  for (const [tokenName, spec] of Object.entries(STRING_TOKENS)) {
    upsertVariable(tokenName, spec.aliases, 'STRING', spec.dark, spec.light);
  }

  for (const [tokenName, spec] of Object.entries(FLOAT_TOKENS)) {
    upsertVariable(tokenName, spec.aliases, 'FLOAT', spec.dark, spec.light);
  }

  console.log('[Coffee Store Theme Migration]', JSON.stringify(report, null, 2));
  figma.notify(
    DRY_RUN
      ? `Dry run: ${report.updated.length} updated, ${report.created.length} to create`
      : `Coffee Store Light/Dark migrated (${report.updated.length} updated, ${report.created.length} created)`
  );
})();
