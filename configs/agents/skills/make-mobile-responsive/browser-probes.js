const viewportState = () => ({
  width: window.innerWidth,
  height: window.innerHeight,
  finePointer: window.matchMedia('(hover: hover) and (pointer: fine)').matches,
  coarsePointer: window.matchMedia('(pointer: coarse)').matches,
});

const horizontalOverflow = () => ({
  overflow: document.documentElement.scrollWidth > document.documentElement.clientWidth,
  scrollWidth: document.documentElement.scrollWidth,
  clientWidth: document.documentElement.clientWidth,
});

const verticalCentering = (rowSelector, childSelectors) => {
  const row = document.querySelector(rowSelector);
  if (!row) return null;
  const center = (el) => {
    const rect = el.getBoundingClientRect();
    return Math.round(rect.top + rect.height / 2);
  };
  const rowRect = row.getBoundingClientRect();
  return {
    rowHeight: Math.round(rowRect.height),
    rowCenter: center(row),
    children: childSelectors.map((selector) => {
      const el = row.querySelector(selector);
      if (!el) return { selector, missing: true };
      return { selector, center: center(el), offsetFromRowCenter: Math.abs(center(el) - center(row)) };
    }),
  };
};

const truncation = (selector) =>
  [...document.querySelectorAll(selector)].map((el) => ({
    text: el.textContent.trim().slice(0, 40),
    truncated: el.scrollWidth > el.clientWidth,
    ellipsis: getComputedStyle(el).textOverflow === 'ellipsis',
    hiddenOverflow: getComputedStyle(el).overflow === 'hidden',
  }));

const elementVisible = (selector) => {
  const el = document.querySelector(selector);
  if (!el) return { selector, missing: true };
  return { selector, visible: getComputedStyle(el).display !== 'none', display: getComputedStyle(el).display };
};

const swapIntegrity = (selector) => ({
  selector,
  occurrences: document.querySelectorAll(selector).length,
  scrollY: Math.round(window.scrollY),
});

const activeAnimations = (selector) => {
  const el = document.querySelector(selector);
  return el ? { animations: el.getAnimations().length, transform: getComputedStyle(el).transform } : null;
};