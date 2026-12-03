// Keep pointer geometry independent from Konva's event hit canvas and MySQL data.
export function resizeFromCorner(start, corner, screenDx, screenDy) {
  const radians = start.rotation * Math.PI / 180;
  const cos = Math.cos(radians);
  const sin = Math.sin(radians);
  // Project pointer motion into the product's own rotated coordinate system.
  const localDx = screenDx * cos + screenDy * sin;
  const localDy = -screenDx * sin + screenDy * cos;
  const fromLeft = corner.includes('left');
  const fromTop = corner.startsWith('top');
  const width = Math.max(20, Math.min(1200, start.width + (fromLeft ? -localDx : localDx)));
  const height = Math.max(20, Math.min(1200, start.height + (fromTop ? -localDy : localDy)));
  // Keep the opposite corner stationary while resizing from any of the four handles.
  const offsetX = fromLeft ? start.width - width : 0;
  const offsetY = fromTop ? start.height - height : 0;
  return {
    x: start.x + offsetX * cos - offsetY * sin,
    y: start.y + offsetX * sin + offsetY * cos,
    width,
    height,
  };
}